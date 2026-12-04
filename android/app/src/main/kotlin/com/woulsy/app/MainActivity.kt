package com.woulsy.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "woulsy/timezone")
            .setMethodCallHandler { call, result ->
                if (call.method == "getLocalTimeZone") result.success(TimeZone.getDefault().id)
                else result.notImplemented()
            }
    }
}
