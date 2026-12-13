package com.example.katchny

import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.hypot
import kotlin.math.roundToInt

internal enum class LiveExercise(
    val id: String, val title: String, val chains: List<List<Int>>, val framing: String,
    val stableFrames: Int = 2,
) {
    SQUAT("squat", "Squat", listOf(listOf(11, 23, 25, 27), listOf(12, 24, 26, 28)),
        "Show your full side profile and feet."),
    PUSH_UP("push-up", "Push-up", armChains, "Show one shoulder, elbow and wrist from the side.", 1),
    SIT_UP("sit-up", "Sit-up", listOf(listOf(11, 23), listOf(12, 24)),
        "Show one shoulder and hip from the side.", 4),
    PULL_UP("pull-up", "Pull-up", armChains, "Keep one shoulder, elbow and wrist visible."),
    JUMPING_JACK("jumping-jack", "Jumping jack", listOf(listOf(15, 11, 12, 16, 27, 28)),
        "Face the camera and keep your hands and feet in view.");

    val endpoints: List<String>
        get() = when (this) {
            SQUAT -> listOf("Standing", "Depth", "Standing")
            PUSH_UP -> listOf("Top", "Bottom", "Top")
            SIT_UP -> listOf("Down", "Up", "Down")
            PULL_UP -> listOf("Hang", "Up", "Hang")
            JUMPING_JACK -> listOf("Closed", "Open", "Closed")
        }

    fun measure(points: List<Pair<Double, Double>>, width: Int): EndpointMeasurement? {
        return when (this) {
        PUSH_UP, PULL_UP -> {
            val (shoulder, elbow, wrist) = points
            val angle = projectedAngle(shoulder, elbow, wrist) ?: return null
            val mode = when {
                this == PUSH_UP && angle >= 145 -> "Top" to true
                this == PUSH_UP && angle <= 115 -> "Bottom" to false
                this == PULL_UP && angle >= 150 && wrist.second < shoulder.second -> "Hang" to true
                this == PULL_UP && angle <= 105 -> "Up" to false
                else -> "Moving" to null
            }
            EndpointMeasurement(mode.first, "Elbow ${angle.roundToInt()}°", mode.second)
        }
        SIT_UP -> {
            val (shoulder, hip) = points
            val dx = abs(shoulder.first - hip.first)
            val rise = hip.second - shoulder.second
            if (hypot(dx, rise) < 1) return null
            val angle = Math.toDegrees(atan2(rise, dx))
            val endpoint = when {
                angle <= 22 -> true
                angle >= 48 -> false
                else -> null
            }
            EndpointMeasurement(
                when (endpoint) { true -> "Down"; false -> "Up"; null -> "Moving" },
                "Torso ${angle.roundToInt()}°", endpoint,
            )
        }
        JUMPING_JACK -> {
            val left = points[1]
            val right = points[2]
            val shoulderWidth = abs(left.first - right.first)
            if (shoulderWidth < width * 0.04) return null
            val stance = abs(points[4].first - points[5].first) / shoulderWidth
            val handsUp = left.second - points[0].second >= 0.35 * shoulderWidth &&
                right.second - points[3].second >= 0.35 * shoulderWidth
            val handsDown = points[0].second > left.second && points[3].second > right.second
            when {
                handsDown && stance <= 1.05 -> EndpointMeasurement("Closed", "Hands down, feet together.", true)
                handsUp && stance >= 1.4 -> EndpointMeasurement("Open", "Hands up, feet apart.", false)
                else -> EndpointMeasurement("Moving", "Open your stance, then return to closed.", null)
            }
        }
        SQUAT -> null
        }
    }

    companion object {
        fun fromId(id: String?) = entries.firstOrNull { it.id == id }
    }
}

private val armChains = listOf(listOf(11, 13, 15), listOf(12, 14, 16))

internal data class EndpointMeasurement(val phase: String, val cue: String, val atStart: Boolean?)

internal class EndpointTracker(private val stableFrames: Int) {
    var reps = 0
        private set
    private var candidate: Boolean? = null
    private var stable = 0
    private var phase: Boolean? = null
    var started = false
        private set
    var reachedOpposite = false
        private set

    fun reset() {
        candidate = null
        stable = 0
        phase = null
        started = false
        reachedOpposite = false
    }

    fun observe(atStart: Boolean?) {
        if (atStart == null || atStart != candidate) {
            candidate = atStart
            stable = 0
        }
        if (atStart == null || ++stable < stableFrames || phase == atStart) return
        phase = atStart
        if (atStart) {
            if (started && reachedOpposite) reps++
            started = true
            reachedOpposite = false
        } else if (started) {
            reachedOpposite = true
        }
    }
}

private fun projectedAngle(a: Pair<Double, Double>, b: Pair<Double, Double>, c: Pair<Double, Double>): Double? {
    val ax = a.first - b.first
    val ay = a.second - b.second
    val cx = c.first - b.first
    val cy = c.second - b.second
    if (minOf(hypot(ax, ay), hypot(cx, cy)) < 1) return null
    return Math.toDegrees(atan2(abs(ax * cy - ay * cx), ax * cx + ay * cy))
}
