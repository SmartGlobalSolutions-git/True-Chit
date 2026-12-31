package com.truechit.app

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val LAUNCHER_CHANNEL = "com.truechit.app/launcher"
        private const val APP_INFO_CHANNEL = "com.truechit.app/app_info"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LAUNCHER_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "openUrl") {
                    val url = call.argument<String>("url")
                    if (url.isNullOrBlank()) {
                        result.error("INVALID_URL", "Download URL is empty", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val trimmed = url.trim()
                        val uri = Uri.parse(trimmed)
                        val intent = when {
                            trimmed.startsWith("tel:", ignoreCase = true) ->
                                Intent(Intent.ACTION_DIAL, uri)
                            trimmed.startsWith("mailto:", ignoreCase = true) ->
                                Intent(Intent.ACTION_SENDTO, uri)
                            else ->
                                Intent(Intent.ACTION_VIEW, uri)
                        }.apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("LAUNCH_FAILED", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_INFO_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "getAppVersion") {
                    try {
                        val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            packageManager.getPackageInfo(
                                packageName,
                                PackageManager.PackageInfoFlags.of(0),
                            )
                        } else {
                            @Suppress("DEPRECATION")
                            packageManager.getPackageInfo(packageName, 0)
                        }
                        result.success(packageInfo.versionName ?: "")
                    } catch (e: Exception) {
                        result.error("APP_INFO_FAILED", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
