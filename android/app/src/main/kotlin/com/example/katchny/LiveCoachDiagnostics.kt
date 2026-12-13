package com.example.katchny

import android.util.Log
import java.util.Locale

internal class LiveCoachDiagnostics(private val exercise: String, val enabled: Boolean) {
    private val session = Integer.toHexString(System.identityHashCode(this))
    private var windowStart = 0L
    private var cameraFrames = 0
    private var poseFrames = 0
    private var usableFrames = 0
    private var inferenceMillis = 0L
    private var previousState: String? = null

    fun event(message: String) {
        if (enabled) Log.i(TAG, "session=$session exercise=$exercise $message")
    }

    fun failure(stage: String, error: Exception) {
        if (enabled) Log.e(TAG, "session=$session exercise=$exercise event=error stage=$stage", error)
    }

    // Called on the camera worker. The delivery rate counts analyzer callbacks,
    // since CameraX may drop camera frames before delivering them to this worker.
    fun frame(now: Long, active: Boolean) {
        if (!enabled) return
        if (!active || windowStart == 0L) {
            windowStart = if (active) now else 0L
            cameraFrames = 0
            poseFrames = 0
            usableFrames = 0
            inferenceMillis = 0L
        }
        if (active) cameraFrames++
    }

    fun pose(now: Long, elapsed: Long, usable: Boolean, state: String, details: String) {
        if (!enabled) return
        poseFrames++
        if (usable) usableFrames++
        inferenceMillis += elapsed
        if (state != previousState) {
            event("event=tracking $state $details")
            previousState = state
        }
        val seconds = (now - windowStart) / 1000.0
        if (seconds >= 2) {
            event(String.format(Locale.US,
                "event=sample analyzerFps=%.1f poseFps=%.1f usable=%d/%d meanInferenceMs=%.1f %s %s",
                cameraFrames / seconds, poseFrames / seconds, usableFrames, poseFrames,
                inferenceMillis.toDouble() / poseFrames, state, details))
            windowStart = now
            cameraFrames = 0
            poseFrames = 0
            usableFrames = 0
            inferenceMillis = 0L
        }
    }

    companion object {
        private const val TAG = "KatchnyPose"
    }
}
