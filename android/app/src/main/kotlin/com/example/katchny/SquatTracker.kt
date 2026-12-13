package com.example.katchny

import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.hypot
import kotlin.math.roundToInt

internal data class SquatFeedback(
    val phase: String,
    val cue: String,
    val heelLift: Boolean = false,
    val atTarget: Boolean = false,
    val heelAngle: Double? = null,
)

internal class SquatTracker(private val depth: Double = 95.0) {
    var reps = 0
        private set
    private var phase = "Calibrating"
    private var standingSince: Long? = null
    private val heels = HeelTracker()
    private var smoothedKnee: Double? = null
    private var smoothedHip: Double? = null
    private var lowestHip = 0.0
    private var lowest = 180.0
    private var depthFrames = 0
    private var standingFrames = 0
    private var reachedDepth = false

    fun reset(): SquatFeedback {
        phase = "Calibrating"
        standingSince = null
        heels.reset()
        smoothedHip = null
        smoothedKnee = null
        lowest = 180.0
        depthFrames = 0
        standingFrames = 0
        reachedDepth = false
        return SquatFeedback(phase, "Show your full side profile and feet.")
    }

    fun observe(
        rawKnee: Double, time: Long,
        points: List<Pair<Double, Double>>, heelVisible: Boolean,
    ): SquatFeedback {
        if (!rawKnee.isFinite()) return reset()
        val knee = smooth(rawKnee, smoothedKnee)
        smoothedKnee = knee

        val hip = smooth(points[1].second, smoothedHip)
        smoothedHip = hip
        val legLength = distance(points[1], points[2]) + distance(points[2], points[3])
        val foot = if (heelVisible) Foot(points[3].second, points[4], points[5]) else null
        val heel = heels.observe(foot, time, knee >= 155 && phase in listOf("Calibrating", "Standing"))
        if (phase == "Calibrating") {
            if (knee < 155) {
                standingSince = null
                return SquatFeedback(phase, "Stand taller.")
            }
            val start = standingSince ?: time.also { standingSince = it }
            if (time - start < 700) return SquatFeedback(phase, "Hold still to calibrate.")
            phase = "Standing"
        }

        val heelLift = heel != null && heel > 8
        if (phase == "Standing" && knee <= 145) {
            phase = "Descending"
            lowest = knee
            lowestHip = hip
            reachedDepth = false
            depthFrames = 0
        }
        if (phase != "Standing") {
            lowest = minOf(lowest, knee)
            depthFrames = if (knee <= depth) depthFrames + 1 else 0
            if (depthFrames >= 3) reachedDepth = true
            lowestHip = maxOf(lowestHip, hip)
            if (phase != "Rising") {
                if (knee >= lowest + 8 && lowestHip - hip >= legLength * 0.04) {
                    phase = "Rising"
                } else if (reachedDepth) {
                    phase = "At depth"
                }
            }
            standingFrames = if (knee >= 155) standingFrames + 1 else 0
            if (standingFrames >= 3) {
                if (reachedDepth) reps++
                phase = "Standing"
                standingFrames = 0
            }
        }
        val cue = when {
            heelLift -> "Keep your heel down."
            phase == "Descending" -> "Bend your knee about ${(knee - depth).coerceAtLeast(0.0).roundToInt()}° more."
            phase == "At depth" -> "Depth reached. Stand back up."
            phase == "Rising" && !reachedDepth -> "Depth missed. Try a little lower next rep."
            phase == "Rising" || knee < 155 -> "Stand taller."
            else -> "Ready. Lower into a squat."
        }
        return SquatFeedback(phase, cue, heelLift, phase == "At depth" || (phase == "Standing" && knee >= 155), heel)
    }

    fun pause() = heels.pause()

    private data class Foot(val ankleY: Double, val heel: Pair<Double, Double>, val toe: Pair<Double, Double>) {
        val length = distance(heel, toe)
        val pitch = Math.toDegrees(atan2(toe.second - heel.second, abs(toe.first - heel.first)))
    }

    private class HeelTracker {
        private val samples = mutableListOf<Foot>()
        private var sampleStart = 0L
        private var rest: Foot? = null
        private var restPitch = 0.0
        private var restLength = 0.0
        private var liftedSince: Long? = null
        private var liftedFrames = 0

        fun reset() {
            rest = null
            pause()
        }

        fun pause() {
            samples.clear()
            clearLift()
        }

        private fun clearLift() {
            liftedSince = null
            liftedFrames = 0
        }

        fun observe(foot: Foot?, time: Long, standing: Boolean): Double? {
            if (foot == null || foot.length < 1) {
                pause()
                return null
            }
            if (rest == null) {
                if (!standing) {
                    pause()
                    return null
                }
                val first = samples.firstOrNull()
                if (first != null && (distance(first.toe, foot.toe) > foot.length * 0.10 ||
                        abs(first.pitch - foot.pitch) > 5)) samples.clear()
                if (samples.isEmpty()) sampleStart = time
                samples.add(foot)
                if (samples.size < 4 || time - sampleStart < 700) return null
                rest = Foot(
                    median { it.ankleY },
                    median { it.heel.first } to median { it.heel.second },
                    median { it.toe.first } to median { it.toe.second },
                )
                restPitch = median { it.pitch }
                restLength = median { it.length }
                samples.clear()
            }

            val reference = checkNotNull(rest)
            val rise = foot.pitch - restPitch
            if (distance(reference.toe, foot.toe) > restLength * 0.18 ||
                foot.length / restLength !in 0.75..1.25) {
                clearLift()
                return null
            }
            if (rise <= 8) {
                clearLift()
                return rise
            }
            if (reference.heel.second - foot.heel.second < restLength * 0.10 ||
                reference.ankleY - foot.ankleY < restLength * 0.04) {
                clearLift()
                return null
            }
            val start = liftedSince ?: time.also { liftedSince = it }
            liftedFrames++
            return rise.takeIf { liftedFrames >= 3 && time - start >= 200 }
        }

        private fun median(value: (Foot) -> Double): Double {
            val sorted = samples.map(value).sorted()
            return (sorted[(sorted.size - 1) / 2] + sorted[sorted.size / 2]) / 2
        }
    }

    private fun smooth(value: Double, previous: Double?): Double =
        previous?.let { it + 0.4 * (value - it) } ?: value

    companion object {
        private fun distance(a: Pair<Double, Double>, b: Pair<Double, Double>) =
            hypot(a.first - b.first, a.second - b.second)

        fun kneeAngle(points: List<Pair<Double, Double>>): Double? {
            val hip = points[1]
            val knee = points[2]
            val ankle = points[3]
            val ax = hip.first - knee.first
            val ay = hip.second - knee.second
            val bx = ankle.first - knee.first
            val by = ankle.second - knee.second
            if (minOf(hypot(ax, ay), hypot(bx, by)) < 1) return null
            return Math.toDegrees(atan2(abs(ax * by - ay * bx), ax * bx + ay * by))
        }
    }
}
