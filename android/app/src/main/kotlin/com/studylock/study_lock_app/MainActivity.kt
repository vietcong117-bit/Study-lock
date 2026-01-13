package com.studylock.study_lock_app // ⚠️ CHÚ Ý: Kiểm tra dòng này (xem chú thích dưới)

import android.app.ActivityManager
import android.content.Context
import android.os.Bundle
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.studylock/pinning"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "startLock") {
                startLockTask() // Lệnh ghim màn hình của Android
                result.success(true)
            } else if (call.method == "stopLock") {
                stopLockTask() // Lệnh gỡ ghim
                result.success(true)
            } else {
                result.notImplemented()
            }
        }
    }
}