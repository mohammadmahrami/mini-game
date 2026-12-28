package com.takhteh.persian_backgammon

import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.SoundPool
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private val soundIds = mutableMapOf<String, Int>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        initSoundPool()

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.takhteh.persian_backgammon/sound",
        ).setMethodCallHandler { call, result ->
            if (call.method == "play") {
                val type = call.argument<String>("type")
                val id = type?.let { soundIds[it] }
                if (id != null) {
                    soundPool?.play(id, 1f, 1f, 1, 0, 1f)
                }
                result.success(null)
            } else {
                result.notImplemented()
            }
        }

        val prefs = getSharedPreferences("takhteh_jamshid_prefs", Context.MODE_PRIVATE)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.takhteh.persian_backgammon/prefs",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getString" -> {
                    val key = call.argument<String>("key")
                    result.success(if (key != null) prefs.getString(key, null) else null)
                }
                "setString" -> {
                    val key = call.argument<String>("key")
                    val value = call.argument<String>("value")
                    if (key != null && value != null) {
                        prefs.edit().putString(key, value).apply()
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.takhteh.persian_backgammon/updater",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getDeviceInfo" -> {
                    val pkgInfo = packageManager.getPackageInfo(packageName, 0)
                    result.success(
                        mapOf(
                            "versionName" to (pkgInfo.versionName ?: "1.3.0"),
                            "supportedAbis" to Build.SUPPORTED_ABIS.toList(),
                            "cacheDir" to cacheDir.absolutePath,
                        ),
                    )
                }
                "installApk" -> {
                    val filePath = call.argument<String>("filePath")
                    if (filePath.isNullOrBlank()) {
                        result.error("INVALID_ARG", "APK path is empty", null)
                        return@setMethodCallHandler
                    }
                    val updatesDir = File(cacheDir, "updates").canonicalFile
                    val apkFile = File(filePath).canonicalFile
                    if (!apkFile.path.startsWith(updatesDir.path + File.separator) ||
                        !apkFile.name.endsWith(".apk", ignoreCase = true)
                    ) {
                        result.error("INVALID_PATH", "APK path must reside inside updates cache", null)
                        return@setMethodCallHandler
                    }
                    if (!apkFile.exists()) {
                        result.error("NOT_FOUND", "APK file does not exist", null)
                        return@setMethodCallHandler
                    }
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                            !packageManager.canRequestPackageInstalls()
                        ) {
                            val settingsIntent = Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:$packageName"),
                            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(settingsIntent)
                            result.success("PERMISSION_REQUIRED")
                            return@setMethodCallHandler
                        }

                        val contentUri = FileProvider.getUriForFile(
                            this,
                            "$packageName.fileprovider",
                            apkFile,
                        )
                        val installIntent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(
                                contentUri,
                                "application/vnd.android.package-archive",
                            )
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(installIntent)
                        result.success("STARTED")
                    } catch (e: Exception) {
                        result.error("INSTALL_FAILED", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun initSoundPool() {
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val pool = SoundPool.Builder()
            .setMaxStreams(4)
            .setAudioAttributes(attrs)
            .build()
        soundPool = pool

        val mapping = mapOf(
            "move" to R.raw.snd_move,
            "dice" to R.raw.snd_dice,
            "hit" to R.raw.snd_hit,
            "bearOff" to R.raw.snd_bearoff,
            "undo" to R.raw.snd_undo,
            "win" to R.raw.snd_win,
        )
        for ((key, resId) in mapping) {
            soundIds[key] = pool.load(this, resId, 1)
        }
    }

    override fun onDestroy() {
        soundPool?.release()
        soundPool = null
        super.onDestroy()
    }
}
