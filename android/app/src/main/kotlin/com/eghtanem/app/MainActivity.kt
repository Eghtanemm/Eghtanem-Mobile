package com.eghtanem.app

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts a tiny channel the video feed uses to keep the screen on while a video
 * is playing (FLAG_KEEP_SCREEN_ON) and to drop the flag as soon as playback
 * stops, the card is disposed or the app goes to the background.
 *
 * The platform's own screen timeout is untouched: only the window flag is
 * toggled, so nothing here can leave the phone unable to sleep.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "com.eghtanem.app/screen_awake"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enable" -> {
                        keepScreenOn(true)
                        result.success(null)
                    }
                    "disable" -> {
                        keepScreenOn(false)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun keepScreenOn(enabled: Boolean) {
        if (enabled) {
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }
}
