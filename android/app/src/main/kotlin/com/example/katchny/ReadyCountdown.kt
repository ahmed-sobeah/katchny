package com.example.katchny

internal class ReadyCountdown {
    var started = false
        private set
    private var readySince: Long? = null
    private var lastReady: Long? = null

    /** Returns null while waiting, 3–1 while counting down, and 0 on the start frame. */
    fun observe(inPosition: Boolean, time: Long, tolerateLoss: Boolean = false): Int? {
        if (started) return 0
        if (!inPosition) {
            if (tolerateLoss && lastReady?.let { time - it <= 450 } == true) {
                val elapsed = time - checkNotNull(readySince)
                return (3 - (elapsed / 1000).toInt()).coerceAtLeast(1)
            }
            resetPending()
            return null
        }
        if (lastReady?.let { time - it > 500 } == true) resetPending()
        lastReady = time
        val start = readySince ?: time.also { readySince = it }
        val remaining = 3 - ((time - start) / 1000).toInt()
        if (remaining <= 0) started = true
        return remaining.coerceAtLeast(0)
    }

    fun resetPending() {
        readySince = null
        lastReady = null
    }
}
