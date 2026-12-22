package com.example.bajavid

import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import com.yausername.youtubedl_android.YoutubeDLRequest
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.UUID
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val executor = Executors.newSingleThreadExecutor()
    private lateinit var channel: MethodChannel
    @Volatile private var activeId: String? = null
    @Volatile private var cancelled = false
    private var sharedLink: String? = null
    private val prefs by lazy { getSharedPreferences("luciernagas", MODE_PRIVATE) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        receiveIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        receiveIntent(intent)
        sharedLink?.let { if (::channel.isInitialized) channel.invokeMethod("sharedLink", it) }
        if (::channel.isInitialized) sharedLink = null
    }

    private fun receiveIntent(intent: Intent?) {
        if (intent?.action == Intent.ACTION_SEND && intent.type?.startsWith("text/") == true) {
            sharedLink = intent.getStringExtra(Intent.EXTRA_TEXT)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "luciernagas/download")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeSharedLink" -> { val value = sharedLink; sharedLink = null; result.success(value) }
                "history" -> result.success(prefs.getString("history", "[]"))
                "hasSeenWelcome" -> result.success(prefs.getBoolean("welcome", false))
                "setSeenWelcome" -> { prefs.edit().putBoolean("welcome", true).apply(); result.success(null) }
                "cancel" -> {
                    cancelled = true
                    activeId?.let { YoutubeDL.destroyProcessById(it) }
                    result.success(null)
                }
                "download" -> {
                    val url = call.argument<String>("url") ?: ""
                    val uri = Uri.parse(url)
                    if ((uri.scheme != "http" && uri.scheme != "https") || uri.host.isNullOrBlank()) {
                        result.error("invalid_url", "El enlace no es válido.", null)
                    } else if (activeId != null) {
                        result.error("busy", "Ya hay una descarga en curso.", null)
                    } else {
                        val id = UUID.randomUUID().toString()
                        activeId = id
                        cancelled = false
                        val quality = call.argument<String>("quality") ?: "best"
                        executor.execute { download(id, url, quality) }
                        result.success(null)
                    }
                }
                "open" -> {
                    try {
                        val intent = Intent(Intent.ACTION_VIEW).setDataAndType(Uri.parse(call.argument<String>("uri")), "video/*")
                            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        startActivity(intent)
                        result.success(true)
                    } catch (_: Exception) { result.success(false) }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun emit(method: String, data: Any?) = runOnUiThread {
        if (::channel.isInitialized) channel.invokeMethod(method, data)
    }

    private fun download(id: String, url: String, quality: String) {
        val workDir = File(cacheDir, "download-$id")
        workDir.mkdirs()
        try {
            YoutubeDL.init(applicationContext)
            FFmpeg.init(applicationContext)
            if (cancelled) throw InterruptedException()
            val request = YoutubeDLRequest(url)
            request.addOption("--no-playlist")
            request.addOption("--no-overwrites")
            request.addOption("--no-mtime")
            request.addOption("--restrict-filenames")
            request.addOption("-o", File(workDir, "video.%(ext)s").absolutePath)
            val format = when (quality) {
                "720" -> "bestvideo[height<=720]+bestaudio/best[height<=720]"
                "480" -> "bestvideo[height<=480]+bestaudio/best[height<=480]"
                else -> "bestvideo+bestaudio/best"
            }
            request.addOption("-f", format)
            YoutubeDL.execute(request, id) { progress, _, _ ->
                emit("progress", progress.toDouble().coerceIn(0.0, 100.0))
            }
            if (cancelled) throw InterruptedException()
            val video = workDir.listFiles()?.firstOrNull { it.isFile && !it.name.endsWith(".part") && !it.name.endsWith(".ytdl") }
                ?: throw IllegalStateException("No se encontró el archivo descargado.")
            val name = "Luciernagas_${System.currentTimeMillis()}.${video.extension}"
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, name)
                put(MediaStore.MediaColumns.MIME_TYPE, when (video.extension.lowercase()) {
                    "mp4", "m4v" -> "video/mp4"
                    "webm" -> "video/webm"
                    else -> "application/octet-stream"
                })
                put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/Luciernagas")
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val destination = contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("No se pudo crear el archivo en Descargas.")
            try {
                val output = contentResolver.openOutputStream(destination)
                    ?: throw IllegalStateException("No se pudo escribir el archivo.")
                output.use { stream -> video.inputStream().use { it.copyTo(stream) } }
                if (cancelled) throw InterruptedException()
                values.clear()
                values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                contentResolver.update(destination, values, null, null)
            } catch (e: Exception) {
                contentResolver.delete(destination, null, null)
                throw e
            }
            val item = JSONObject().put("name", name).put("uri", destination.toString())
                .put("date", System.currentTimeMillis())
            val history = JSONArray(prefs.getString("history", "[]"))
            val updated = JSONArray().put(item)
            for (i in 0 until minOf(history.length(), 99)) updated.put(history.getJSONObject(i))
            prefs.edit().putString("history", updated.toString()).apply()
            emit("complete", item.toString())
        } catch (e: Exception) {
            emit("failure", if (cancelled || e is InterruptedException || e is YoutubeDL.CanceledException)
                "Descarga cancelada." else "No se pudo descargar. Comprueba el enlace, la conexión y el espacio disponible.")
        } finally {
            workDir.deleteRecursively()
            activeId = null
        }
    }

    override fun onDestroy() {
        // La descarga no es un servicio: puede interrumpirse si Android cierra la app.
        if (isFinishing) { cancelled = true; activeId?.let { YoutubeDL.destroyProcessById(it) } }
        super.onDestroy()
    }
}
