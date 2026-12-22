package com.example.bajavid

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.ContentValues
import android.content.Intent
import android.os.Environment
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.MediaStore
import android.util.Log
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import com.yausername.youtubedl_android.YoutubeDLRequest
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.UUID
import java.util.concurrent.Executors

class DownloadService : Service() {
    companion object {
        @Volatile var active = false
            private set
        @Volatile var progress = 0.0
            private set
        @Volatile private var cancelled = false
        @Volatile private var processId: String? = null
        @Volatile var listener: ((String, Any?) -> Unit)? = null
        @Synchronized fun reserve(): Boolean {
            if (active) return false
            active = true
            cancelled = false
            progress = 0.0
            return true
        }
        @Synchronized fun release() { active = false; processId = null }
        fun cancel() {
            cancelled = true
            processId?.let { id -> Thread { YoutubeDL.destroyProcessById(id) }.start() }
        }
    }

    private val executor = Executors.newSingleThreadExecutor()
    private val handler = Handler(Looper.getMainLooper())
    private val prefs by lazy { getSharedPreferences("luciernagas", MODE_PRIVATE) }
    private val notifications by lazy { getSystemService(NotificationManager::class.java) }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        notifications.createNotificationChannel(NotificationChannel("downloads", "Descargas", NotificationManager.IMPORTANCE_LOW))
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == "cancel") {
            cancel()
            return START_NOT_STICKY
        }
        val url = intent?.getStringExtra("url")
        if (url == null) { release(); stopSelf(); return START_NOT_STICKY }
        try {
            startForeground(1, notification("Preparando descarga…", -1))
        } catch (error: RuntimeException) {
            Log.e("Luciernagas", "No se pudo iniciar el servicio de descarga", error)
            release()
            emit("failure", "No se pudo iniciar la descarga en segundo plano. Revisa las notificaciones y vuelve a intentarlo.")
            stopSelf()
            return START_NOT_STICKY
        }
        val quality = intent.getStringExtra("quality") ?: "best"
        executor.execute { download(url, quality) }
        return START_NOT_STICKY
    }

    private fun notification(text: String, percentage: Int): Notification {
        val open = PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val cancelIntent = Intent(this, DownloadService::class.java).setAction("cancel")
        val cancel = PendingIntent.getService(this, 1, cancelIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        return Notification.Builder(this, "downloads")
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setContentTitle("Luciernagas")
            .setContentText(text)
            .setContentIntent(open)
            .setOngoing(true)
            .setProgress(100, percentage.coerceAtLeast(0), percentage < 0)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Cancelar", cancel)
            .build()
    }

    private fun emit(method: String, value: Any?) = handler.post { listener?.invoke(method, value) }

    private fun record(item: JSONObject) {
        val history = JSONArray(prefs.getString("history", "[]"))
        val updated = JSONArray().put(item)
        for (i in 0 until minOf(history.length(), 99)) updated.put(history.getJSONObject(i))
        prefs.edit().putString("history", updated.toString()).apply()
    }

    private fun download(url: String, quality: String) {
        val id = UUID.randomUUID().toString()
        processId = id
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
            var lastPercent = -1
            YoutubeDL.execute(request, id) { value, _, _ ->
                progress = if (value.isFinite()) value.toDouble().coerceIn(0.0, 100.0) else 0.0
                emit("progress", progress)
                val rounded = progress.toInt()
                if (rounded != lastPercent) {
                    lastPercent = rounded
                    try {
                        notifications.notify(1, notification("Descargando $rounded %", rounded))
                    } catch (error: RuntimeException) {
                        Log.w("Luciernagas", "No se pudo actualizar la notificación", error)
                    }
                }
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
                .put("date", System.currentTimeMillis()).put("status", "completed")
            record(item)
            emit("complete", item.toString())
        } catch (e: LinkageError) {
            Log.e("Luciernagas", "No se pudo cargar el motor de descarga", e)
            emit("failure", "No se pudo cargar el motor de descarga en este dispositivo.")
        } catch (e: Exception) {
            val wasCancelled = cancelled || e is InterruptedException || e is YoutubeDL.CanceledException
            val item = JSONObject().put("name", if (wasCancelled) "Descarga cancelada" else "Descarga fallida")
                .put("date", System.currentTimeMillis()).put("status", if (wasCancelled) "cancelled" else "failed")
                .put("url", url).put("quality", quality)
            record(item)
            emit("failure", if (wasCancelled) "Descarga cancelada."
                else "No se pudo descargar. Comprueba el enlace, la conexión y el espacio disponible.")
        } finally {
            workDir.deleteRecursively()
            release()
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
        }
    }

    override fun onDestroy() {
        cancel()
        executor.shutdown()
        super.onDestroy()
    }
}
