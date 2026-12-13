package com.example.katchny

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool

internal class LiveCoachAudio(context: Context, onReady: (Boolean) -> Unit) {
    private val pool = SoundPool.Builder()
        .setMaxStreams(1)
        .setAudioAttributes(
            AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build(),
        ).build()
    private val sounds = mutableMapOf<Int, Int>()
    private val loaded = mutableSetOf<Int>()
    private var current = 0
    private val readyClip: Int
    private val repClips: List<Int>

    init {
        val cues = listOf(
            R.raw.coach_countdown_3, R.raw.coach_countdown_2, R.raw.coach_countdown_1, R.raw.coach_countdown_go,
            R.raw.coach_framing, R.raw.coach_push_start, R.raw.coach_sit_start,
            R.raw.coach_pull_start, R.raw.coach_jack_start,
            R.raw.coach_voice_enabled, R.raw.coach_heel_down, R.raw.coach_squat_ready,
            R.raw.coach_squat_depth, R.raw.coach_rep_done, R.raw.coach_push_top,
            R.raw.coach_push_bottom, R.raw.coach_sit_down, R.raw.coach_sit_up,
            R.raw.coach_pull_hang, R.raw.coach_pull_up, R.raw.coach_jack_closed, R.raw.coach_jack_open,
        )
        val counts = listOf(
            R.raw.coach_rep_1, R.raw.coach_rep_2, R.raw.coach_rep_3, R.raw.coach_rep_4,
            R.raw.coach_rep_5, R.raw.coach_rep_6, R.raw.coach_rep_7, R.raw.coach_rep_8,
            R.raw.coach_rep_9, R.raw.coach_rep_10, R.raw.coach_rep_11, R.raw.coach_rep_12,
            R.raw.coach_rep_13, R.raw.coach_rep_14, R.raw.coach_rep_15, R.raw.coach_rep_16,
            R.raw.coach_rep_17, R.raw.coach_rep_18, R.raw.coach_rep_19, R.raw.coach_rep_20,
        )
        repClips = counts
        val controlClip = R.raw.coach_voice_enabled
        pool.setOnLoadCompleteListener { _, id, status ->
            if (status == 0) loaded.add(id)
            if (id == sounds[controlClip]) onReady(status == 0)
        }
        readyClip = pool.load(context, controlClip, 1)
        sounds[controlClip] = readyClip
        for (resource in (cues + counts).filter { it != controlClip }) {
            sounds[resource] = pool.load(context, resource, 1)
        }
        if (readyClip == 0) onReady(false)
    }

    fun announceRep(count: Int): Boolean = play(repClips.getOrNull(count - 1) ?: R.raw.coach_rep_done)

    fun play(resource: Int): Boolean {
        val id = sounds[resource] ?: return false
        if (id !in loaded) return false
        stop()
        current = pool.play(id, 1f, 1f, 1, 0, 1f)
        return current != 0
    }

    fun stop() {
        if (current != 0) pool.stop(current)
        current = 0
    }

    fun close() {
        pool.setOnLoadCompleteListener(null)
        pool.release()
    }
}
