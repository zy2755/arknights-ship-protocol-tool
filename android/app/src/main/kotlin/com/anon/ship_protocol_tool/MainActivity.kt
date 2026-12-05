package com.anon.ship_protocol_tool

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "ship_protocol_tool/prefs"
    private val prefsName = "ship_protocol_tool"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                val prefs = getSharedPreferences(prefsName, MODE_PRIVATE)
                when (call.method) {
                    "getString" -> result.success(
                        prefs.getString(call.argument<String>("key"), null)
                    )
                    "setString" -> {
                        prefs.edit()
                            .putString(
                                call.argument<String>("key"),
                                call.argument<String>("value")
                            )
                            .apply()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
