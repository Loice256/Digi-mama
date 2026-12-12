package org.digimama.digimama_app

import android.content.Intent
import android.net.Uri
import android.telecom.TelecomManager
import android.telecom.VideoProfile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "org.digimama.digimama_app/emergency_call"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                // SOS: open the dialer with the number filled in.
                "dialNumber" -> {
                    val phone = call.argument<String>("phone")?.trim().orEmpty()
                    if (phone.isEmpty()) {
                        result.success(false)
                    } else {
                        result.success(openDialer(phone, video = false))
                    }
                }
                // Asha: video call via the dialer (video mode) or WhatsApp.
                "videoCall" -> {
                    val phone = call.argument<String>("phone")?.trim().orEmpty()
                    val waDigits = call.argument<String>("waDigits")?.trim().orEmpty()
                    val via = call.argument<String>("via") ?: "phone"
                    when {
                        phone.isEmpty() -> result.success(false)
                        via == "whatsapp" -> result.success(openWhatsApp(waDigits))
                        else -> result.success(openDialer(phone, video = true))
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun openDialer(phone: String, video: Boolean): Boolean {
        return try {
            val intent = Intent(Intent.ACTION_DIAL).apply {
                data = Uri.parse("tel:$phone")
                if (video) {
                    // Ask the dialer to start a two-way video call (ViLTE)
                    // where the network and phone support it.
                    putExtra(
                        TelecomManager.EXTRA_START_CALL_WITH_VIDEO_STATE,
                        VideoProfile.STATE_BIDIRECTIONAL
                    )
                }
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun openWhatsApp(digits: String): Boolean {
        if (digits.isEmpty()) return false
        val uri = Uri.parse("https://wa.me/$digits")
        for (pkg in listOf("com.whatsapp", "com.whatsapp.w4b", null)) {
            try {
                val intent = Intent(Intent.ACTION_VIEW, uri).apply {
                    if (pkg != null) setPackage(pkg)
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                if (pkg == null || intent.resolveActivity(packageManager) != null) {
                    startActivity(intent)
                    return true
                }
            } catch (_: Exception) {
                // Try the next option.
            }
        }
        return false
    }
}
