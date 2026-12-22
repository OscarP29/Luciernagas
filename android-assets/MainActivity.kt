package com.example.bajavid

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

class MainActivity : FlutterActivity() {
    private lateinit var channel: MethodChannel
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
        if (::channel.isInitialized) {
            sharedLink?.let { channel.invokeMethod("sharedLink", it) }
            sharedLink = null
        }
    }

    private fun receiveIntent(intent: Intent?) {
        if (intent?.action == Intent.ACTION_SEND && intent.type?.startsWith("text/") == true) {
            sharedLink = intent.getStringExtra(Intent.EXTRA_TEXT)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "luciernagas/download")
        DownloadService.listener = { method, data -> runOnUiThread { channel.invokeMethod(method, data) } }
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeSharedLink" -> { val value = sharedLink; sharedLink = null; result.success(value) }
                "history" -> result.success(prefs.getString("history", "[]"))
                "status" -> result.success(mapOf("active" to DownloadService.active, "progress" to DownloadService.progress))
                "hasSeenWelcome" -> result.success(prefs.getBoolean("welcome", false))
                "setSeenWelcome" -> { prefs.edit().putBoolean("welcome", true).apply(); result.success(null) }
                "cancel" -> { DownloadService.cancel(); result.success(null) }
                "download" -> {
                    val url = call.argument<String>("url") ?: ""
                    val uri = Uri.parse(url)
                    if ((uri.scheme != "http" && uri.scheme != "https") || uri.host.isNullOrBlank()) {
                        result.error("invalid_url", "El enlace no es válido.", null)
                    } else if (!DownloadService.reserve()) {
                        result.error("busy", "Ya hay una descarga en curso.", null)
                    } else {
                        try {
                            if (Build.VERSION.SDK_INT >= 33 &&
                                checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                                requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 10)
                            }
                            val service = Intent(this, DownloadService::class.java)
                                .putExtra("url", url).putExtra("quality", call.argument<String>("quality") ?: "best")
                            startForegroundService(service)
                            result.success(null)
                        } catch (e: Exception) {
                            DownloadService.release()
                            result.error("start_failed", "No se pudo iniciar la descarga.", null)
                        }
                    }
                }
                "open" -> {
                    try {
                        val uri = Uri.parse(call.argument<String>("uri"))
                        startActivity(Intent(Intent.ACTION_VIEW).setDataAndType(uri, contentResolver.getType(uri) ?: "video/*")
                            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
                        result.success(true)
                    } catch (_: Exception) { result.success(false) }
                }
                "openReleases" -> {
                    try {
                        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://github.com/OscarP29/Luciernagas/releases")))
                        result.success(true)
                    } catch (_: Exception) { result.success(false) }
                }
                "checkUpdates" -> checkUpdates(result)
                else -> result.notImplemented()
            }
        }
    }

    private fun checkUpdates(result: MethodChannel.Result) {
        val appVersion = packageManager.getPackageInfo(packageName, 0).versionName ?: "0.0.0"
        Thread {
            var connection: HttpURLConnection? = null
            try {
                connection = URL("https://api.github.com/repos/OscarP29/Luciernagas/releases/latest")
                    .openConnection() as HttpURLConnection
                connection.connectTimeout = 10000
                connection.readTimeout = 10000
                connection.setRequestProperty("Accept", "application/vnd.github+json")
                connection.setRequestProperty("User-Agent", "Luciernagas-Android")
                val status = connection.responseCode
                val response = if (status == 200) JSONObject(connection.inputStream.bufferedReader().use { it.readText() }) else null
                val tag = response?.optString("tag_name")
                val versionPattern = Regex("^v?(\\d+)\\.(\\d+)\\.(\\d+)$")
                val latest = tag?.let { versionPattern.matchEntire(it) }
                val current = versionPattern.matchEntire(appVersion)
                val outcome = when {
                    status == 404 -> "no_release"
                    status != 200 -> "error"
                    latest == null || current == null -> "unknown_version"
                    else -> {
                        val a = latest.groupValues.drop(1).map { it.toLongOrNull() ?: 0L }
                        val b = current.groupValues.drop(1).map { it.toLongOrNull() ?: 0L }
                        if ((0..2).firstOrNull { a[it] != b[it] }?.let { a[it] > b[it] } == true) "update" else "current"
                    }
                }
                Handler(Looper.getMainLooper()).post { result.success(mapOf("status" to outcome, "tag" to tag, "current" to appVersion)) }
            } catch (_: Exception) {
                Handler(Looper.getMainLooper()).post { result.success(mapOf("status" to "error")) }
            } finally {
                connection?.disconnect()
            }
        }.start()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        DownloadService.listener = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
