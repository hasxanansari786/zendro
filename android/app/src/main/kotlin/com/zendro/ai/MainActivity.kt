package com.zendro.ai

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.zendro.ai/actions"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "makeCall" -> {
                        val number = call.argument<String>("number")?.trim() ?: ""
                        if (number.isEmpty()) {
                            result.error("NO_NUMBER", "Phone number missing", null)
                            return@setMethodCallHandler
                        }
                        val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:$number"))
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success("Dialer opened for $number")
                    }

                    "openApp" -> {
                        val packageName = call.argument<String>("packageName")?.trim() ?: ""
                        if (packageName.isEmpty()) {
                            result.error("NO_PKG", "Package name missing", null)
                            return@setMethodCallHandler
                        }
                        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
                        if (launchIntent != null) {
                            launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(launchIntent)
                            result.success("Opened $packageName")
                        } else {
                            result.error("NOT_INSTALLED", "App not installed: $packageName", null)
                        }
                    }

                    "openUrl" -> {
                        val url = call.argument<String>("url")?.trim() ?: ""
                        if (url.isEmpty()) {
                            result.error("NO_URL", "URL missing", null)
                            return@setMethodCallHandler
                        }
                        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success("Opened $url")
                    }

                    "openAccessibilitySettings" -> {
                        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success("Opened Accessibility Settings")
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
