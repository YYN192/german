package dev.yyn192.stufe

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dev.yyn192.stufe/intents",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                // "German voice not installed" banner (brief §7.1).
                "openTtsSettings" -> {
                    val opened = try {
                        startActivity(
                            Intent("com.android.settings.TTS_SETTINGS")
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                        )
                        true
                    } catch (e: Exception) {
                        false
                    }
                    result.success(opened)
                }
                else -> result.notImplemented()
            }
        }
    }
}
