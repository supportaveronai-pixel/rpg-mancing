package com.kyzen.rpg_mancing

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.math.abs

class MainActivity : FlutterActivity() {
    private val channel = "rpgmancing/display"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setFps" -> {
                        val target = (call.arguments as? Number)?.toFloat() ?: 60f
                        try {
                            @Suppress("DEPRECATION")
                            val display = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                                display
                            } else {
                                windowManager.defaultDisplay
                            }
                            @Suppress("DEPRECATION")
                            val modes = display?.supportedModes ?: emptyArray()
                            val dw = display?.width ?: 0
                            val dh = display?.height ?: 0
                            val best = modes.minByOrNull {
                                abs(it.refreshRate - target) +
                                    if (it.physicalWidth == dw && it.physicalHeight == dh) 0f else 5f
                            }
                            if (best != null) {
                                val attrs = window.attributes
                                attrs.preferredDisplayModeId = best.modeId
                                window.attributes = attrs
                                result.success(
                                    mapOf(
                                        "mode" to best.modeId,
                                        "rate" to best.refreshRate.toDouble()
                                    )
                                )
                            } else {
                                result.success(null)
                            }
                        } catch (e: Exception) {
                            result.error("ERR", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
