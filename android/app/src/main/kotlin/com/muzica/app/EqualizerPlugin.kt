package com.muzica.app

import android.media.audiofx.BassBoost
import android.media.audiofx.Equalizer
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class EqualizerPlugin(channel: MethodChannel) : MethodChannel.MethodCallHandler {

    private var equalizer: Equalizer? = null
    private var bassBoost: BassBoost? = null
    private var currentSessionId: Int = -1

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "init" -> {
                val sessionId = call.argument<Int>("sessionId") ?: 0
                initEffects(sessionId)
                result.success(null)
            }
            "setEnabled" -> {
                val enabled = call.argument<Boolean>("enabled") ?: false
                try {
                    equalizer?.enabled = enabled
                    bassBoost?.enabled = enabled
                } catch (e: Exception) {
                    Log.w(TAG, "setEnabled: ${e.message}")
                }
                result.success(null)
            }
            "setBands" -> {
                val bands = call.argument<List<Double>>("bands")
                    ?: return result.success(null)
                val eq = equalizer ?: return result.success(null)
                for (i in bands.indices) {
                    if (i >= eq.numberOfBands) break
                    val millibels = (bands[i] * 100.0).toInt().toShort()
                    try { eq.setBandLevel(i.toShort(), millibels) }
                    catch (e: Exception) { Log.w(TAG, "setBand[$i]: ${e.message}") }
                }
                result.success(null)
            }
            "setBassBoost" -> {
                val strength = (call.argument<Int>("strength") ?: 0).toShort()
                try { bassBoost?.setStrength(strength) }
                catch (e: Exception) { Log.w(TAG, "setBassBoost: ${e.message}") }
                result.success(null)
            }
            "release" -> {
                release()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun initEffects(sessionId: Int) {
        if (sessionId == currentSessionId && equalizer != null) return
        release()
        currentSessionId = sessionId
        try {
            equalizer = Equalizer(0, sessionId)
        } catch (e: Exception) {
            Log.w(TAG, "Equalizer init failed: ${e.message}")
        }
        try {
            bassBoost = BassBoost(0, sessionId)
        } catch (e: Exception) {
            Log.w(TAG, "BassBoost init failed: ${e.message}")
        }
    }

    private fun release() {
        try { equalizer?.release() } catch (_: Exception) {}
        try { bassBoost?.release() } catch (_: Exception) {}
        equalizer = null
        bassBoost = null
    }

    companion object {
        private const val TAG = "MuzicaEQ"
    }
}
