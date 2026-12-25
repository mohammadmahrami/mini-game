package com.takhteh.persian_backgammon

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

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
