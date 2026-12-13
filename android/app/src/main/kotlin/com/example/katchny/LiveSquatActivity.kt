package com.example.katchny

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.RectF
import android.os.Bundle
import android.os.SystemClock
import android.media.AudioManager
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.content.res.ColorStateList
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.FrameLayout
import android.view.View
import android.util.Range
import android.widget.LinearLayout
import android.widget.TextView
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.UseCaseGroup
import androidx.camera.view.PreviewView
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.content.ContextCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.poselandmarker.PoseLandmarker
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

class LiveSquatActivity : ComponentActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private val framePending = AtomicBoolean()
    private val tracker = SquatTracker()
    private lateinit var diagnostics: LiveCoachDiagnostics
    private var previousOverlay: String? = null
    private val countdown = ReadyCountdown()
    private var sessionReady = false
    private var announcedCountdown: Int? = null
    private val correctionReps = mutableListOf<Int>()
    private lateinit var exercise: LiveExercise
    private lateinit var endpoints: EndpointTracker
    private val reps get() = if (exercise == LiveExercise.SQUAT) tracker.reps else endpoints.reps
    private var trackedSide: List<Int>? = null
    private var lastValidPoseAt: Long? = null
    private var landmarker: PoseLandmarker? = null
    private var analysis: ImageAnalysis? = null
    private var lastFrame = -100L
    private val unclearHeelReps = mutableListOf<Int>()
    private var heelRiseInRep: Double? = null
    private var heelUnclearInRep = false
    private var paused = false
    private var reviewing = false
    private var displayedReps = 0
    private val voiceSettings by lazy { getSharedPreferences("live_coach", MODE_PRIVATE) }
    private var audible = false
    private var voice: LiveCoachAudio? = null
    private var lastSpoken = 0
    private var lastSpokenAt = 0L
    private var activeSince: Long? = null
    private var activeMillis = 0L
    private var trackedFrames = 0
    private var analyzedFrames = 0
    private var trackingInterruptions = 0
    private var wasTracking = false
    @Volatile private var running = false
    private lateinit var preview: PreviewView
    private lateinit var poseOverlay: PoseOverlay
    private lateinit var headline: TextView
    private lateinit var cue: TextView
    private lateinit var pauseButton: Button
    private lateinit var voiceButton: Button
    private lateinit var repLabel: TextView
    private lateinit var voiceStatus: TextView

    private val permission = registerForActivityResult(ActivityResultContracts.RequestPermission()) { allowed ->
        if (allowed) connectCamera() else {
            headline.text = "Camera access needed"
            cue.text = "Allow camera access in Android settings, then reopen Live Form Check."
            pauseButton.isEnabled = false
        }
    }

    private val lightTheme by lazy { intent.getBooleanExtra("lightTheme", false) }
    private val pageColor get() = if (lightTheme) Color.rgb(247, 248, 252) else Color.rgb(10, 13, 20)
    private val panelColor get() = if (lightTheme) Color.WHITE else Color.rgb(19, 24, 35)
    private val textColor get() = if (lightTheme) Color.rgb(23, 25, 35) else Color.WHITE
    private val accentColor get() = if (lightTheme) Color.rgb(83, 13, 242) else Color.rgb(190, 154, 255)
    private val buttonColor get() = if (lightTheme) Color.rgb(83, 13, 242) else Color.rgb(90, 15, 255)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        exercise = LiveExercise.fromId(intent.getStringExtra("exercise")) ?: LiveExercise.SQUAT
        diagnostics = LiveCoachDiagnostics(exercise.id,
            (applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0)
        endpoints = EndpointTracker(exercise.stableFrames)
        volumeControlStream = AudioManager.STREAM_MUSIC
        audible = voiceSettings.getBoolean("voice_enabled", false)
        diagnostics.event("event=session_start voiceEnabled=$audible stableFrames=${exercise.stableFrames}")
        androidx.core.view.WindowCompat.getInsetsController(window, window.decorView).apply {
            isAppearanceLightStatusBars = lightTheme
            isAppearanceLightNavigationBars = lightTheme
        }
        buildScreen()
        voice = LiveCoachAudio(this) { ready ->
            runOnUiThread {
                if (isDestroyed) return@runOnUiThread
                diagnostics.event("event=audio_ready ready=$ready")
                voiceButton.isEnabled = ready
                voiceStatus.text = if (ready) "" else "Voice clips could not load."
                voiceStatus.visibility = if (ready) View.GONE else View.VISIBLE
            }
        }
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
            connectCamera()
        } else {
            permission.launch(Manifest.permission.CAMERA)
        }
    }

    private fun buildScreen() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(pageColor)
        }
        ViewCompat.setOnApplyWindowInsetsListener(root) { view, insets ->
            val bars = insets.getInsets(WindowInsetsCompat.Type.systemBars())
            view.setPadding(bars.left + dp(16), bars.top + dp(12), bars.right + dp(16), bars.bottom + dp(12))
            insets
        }
        setContentView(root)
        root.addView(label(exercise.title, 24f).apply { setTypeface(null, Typeface.BOLD) })
        val header = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            background = panel(panelColor)
            setPadding(dp(14), dp(4), dp(14), dp(4))
        }
        headline = label("Starting camera…", 15f)
        header.addView(headline, LinearLayout.LayoutParams(0, -2, 1f))
        repLabel = label("0 reps", 26f).apply {
            setTypeface(null, Typeface.BOLD)
            setTextColor(accentColor)
        }
        header.addView(repLabel)
        root.addView(header)
        preview = PreviewView(this).apply {
            implementationMode = PreviewView.ImplementationMode.COMPATIBLE
            scaleType = PreviewView.ScaleType.FIT_CENTER
            setBackgroundColor(Color.BLACK)
            contentDescription = "Live camera preview"
        }
        poseOverlay = PoseOverlay()
        val cameraFrame = FrameLayout(this).apply {
            addView(preview, FrameLayout.LayoutParams(-1, -1))
            addView(poseOverlay, FrameLayout.LayoutParams(-1, -1))
        }
        cameraFrame.background = panel(Color.BLACK)
        cameraFrame.clipToOutline = true
        root.addView(cameraFrame, LinearLayout.LayoutParams(-1, 0, 1f).apply {
            topMargin = dp(10)
            bottomMargin = dp(10)
        })
        cue = label(exercise.framing, 16f).apply {
            background = panel(panelColor)
            setPadding(dp(14), dp(10), dp(14), dp(10))
            minHeight = dp(56)
        }
        root.addView(cue)
        voiceStatus = label("Loading voice…", 12f).apply { setTextColor(if (lightTheme) Color.rgb(85, 91, 102) else Color.LTGRAY) }
        root.addView(voiceStatus)
        val actions = LinearLayout(this).apply {
            gravity = Gravity.CENTER; orientation = LinearLayout.HORIZONTAL
        }
        pauseButton = action("Pause").apply {
            isEnabled = false
            setOnClickListener {
                if (reviewing || paused) resumeTracking() else pauseTracking()
            }
        }
        actions.addView(pauseButton, actionWidth())
        voiceButton = action(if (audible) "Voice on" else "Voice off").apply {
            isEnabled = false
            setOnClickListener {
                audible = !audible
                text = if (audible) "Voice on" else "Voice off"
                if (audible) {
                    if (playVoice(R.raw.coach_voice_enabled, "toggle")) {
                        lastSpokenAt = SystemClock.elapsedRealtime()
                        voiceStatus.visibility = View.GONE
                    } else {
                        audible = false
                        text = "Voice off"
                        voiceStatus.text = "Voice playback failed. Try again."
                        voiceStatus.visibility = View.VISIBLE
                    }
                } else voice?.stop()
                diagnostics.event("event=voice_setting enabled=$audible")
                voiceSettings.edit().putBoolean("voice_enabled", audible).apply()
            }
        }
        actions.addView(voiceButton, actionWidth())
        val finish = action("Finish", primary = true).apply { setOnClickListener { finishSession() } }
        actions.addView(finish, actionWidth())
        root.addView(actions)
    }

    private fun label(value: String, size: Float) = TextView(this).apply {
        text = value
        textSize = size
        setTextColor(textColor)
        setPadding(0, dp(8), 0, dp(8))
    }

    private fun panel(color: Int) = GradientDrawable().apply {
        setColor(color)
        cornerRadius = dp(14).toFloat()
    }

    private fun action(textLabel: String, primary: Boolean = false) = Button(this).apply {
        text = textLabel
        isAllCaps = false
        setTextColor(if (primary) Color.WHITE else textColor)
        setPadding(dp(4), 0, dp(4), 0)
        minWidth = 0
        minimumWidth = 0
        background = panel(if (primary) buttonColor else if (lightTheme) panelColor else Color.rgb(29, 34, 48))
        backgroundTintList = ColorStateList.valueOf(if (primary) buttonColor else if (lightTheme) panelColor else Color.rgb(29, 34, 48))
    }

    private fun actionWidth() = LinearLayout.LayoutParams(0, dp(48), 1f).apply {
        topMargin = dp(10)
        marginEnd = dp(5)
    }

    private fun startActiveTime() {
        if (sessionReady && activeSince == null && !paused && !reviewing && pauseButton.isEnabled) {
            activeSince = SystemClock.elapsedRealtime()
        }
    }

    private fun stopActiveTime() {
        activeSince?.let { activeMillis += SystemClock.elapsedRealtime() - it }
        activeSince = null
    }

    private fun connectCamera() {
        preview.post { bindCamera() }
    }

    private fun bindCamera() {
        if (isFinishing || isDestroyed) return
        val camera = ProcessCameraProvider.getInstance(this)
        camera.addListener({
            if (isDestroyed || isFinishing) return@addListener
            try {
                val provider = camera.get()
                val useCase = ImageAnalysis.Builder()
                    .setTargetResolution(android.util.Size(640, 480))
                    .setOutputImageFormat(ImageAnalysis.OUTPUT_IMAGE_FORMAT_RGBA_8888)
                    .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                    .build()
                analysis = useCase
                useCase.setAnalyzer(worker, ::analyze)
                val cameraPreview = Preview.Builder().setTargetFrameRate(Range(24, 30)).build()
                cameraPreview.setSurfaceProvider(preview.surfaceProvider)
                val group = UseCaseGroup.Builder().addUseCase(cameraPreview).addUseCase(useCase)
                preview.viewPort?.let(group::setViewPort)
                provider.bindToLifecycle(this, CameraSelector.DEFAULT_FRONT_CAMERA, group.build())
                diagnostics.event("event=camera_bound lens=front")
                pauseButton.isEnabled = true
                startActiveTime()
            } catch (error: Exception) {
                diagnostics.failure("camera_bind", error)
                showFailure("The front camera could not start.")
            }
        }, ContextCompat.getMainExecutor(this))
    }

    private fun analyze(frame: ImageProxy) {
        try {
            val time = SystemClock.elapsedRealtime()
            diagnostics.frame(time, running)
            if (!running || time - lastFrame < 30 || !framePending.compareAndSet(false, true)) return
            lastFrame = time
            val source = frame.toBitmap()
            val rotation = frame.imageInfo.rotationDegrees
            val rotateBuffer = Matrix().apply { postRotate(rotation.toFloat()) }
            val rotatedBounds = RectF(0f, 0f, source.width.toFloat(), source.height.toFloat())
            rotateBuffer.mapRect(rotatedBounds)
            rotateBuffer.postTranslate(-rotatedBounds.left, -rotatedBounds.top)
            val uprightToBuffer = Matrix()
            val bufferToSensor = Matrix()
            val mappingValid = rotateBuffer.invert(uprightToBuffer) &&
                frame.imageInfo.sensorToBufferTransformMatrix.invert(bufferToSensor)
            val bitmap = if (rotation == 0) source else {
                Bitmap.createBitmap(source, 0, 0, source.width, source.height, rotateBuffer, true).also {
                    if (it !== source) source.recycle()
                }
            }
            val width = bitmap.width
            val height = bitmap.height
            val detector = landmarker ?: PoseLandmarker.createFromOptions(
                this,
                PoseLandmarker.PoseLandmarkerOptions.builder()
                    .setBaseOptions(BaseOptions.builder().setModelAssetPath("pose_landmarker_full.task").build())
                    .setRunningMode(RunningMode.VIDEO).setNumPoses(1).build(),
            ).also { landmarker = it }
            val input = BitmapImageBuilder(bitmap).build()
            val inferenceStart = SystemClock.elapsedRealtime()
            val result = try { detector.detectForVideo(input, time) } finally { input.close() }
            val inferenceMillis = SystemClock.elapsedRealtime() - inferenceStart
            val joints = result.landmarks().firstOrNull()
            val visibility = if (exercise == LiveExercise.PUSH_UP || exercise == LiveExercise.SIT_UP) 0.4f else 0.5f
            val candidates = if (joints == null) emptyList() else exercise.chains.filter { chain ->
                chain.all { index ->
                    jointUsable(joints[index], visibility)
                }
            }
            val previousSide = trackedSide
            val temporaryLoss = previousSide != null &&
                lastValidPoseAt?.let { time - it <= 450 } == true
            val side = previousSide?.takeIf { it in candidates }
                ?: if (temporaryLoss) null else candidates.maxByOrNull { chain ->
                    chain.minOf { joints!![it].visibility().orElse(0f) }
                }
            if (side != null) {
                if (side != previousSide) { tracker.reset(); endpoints.reset() }
                trackedSide = side
                lastValidPoseAt = time
            } else if (!temporaryLoss) {
                trackedSide = null
            }
            val footIndices = if (exercise == LiveExercise.SQUAT && side != null) {
                val foot = if (side.last() == 27) listOf(29, 31) else listOf(30, 32)
                foot.takeIf { indices -> indices.all { index ->
                    jointUsable(joints!![index], 0.5f)
                } }.orEmpty()
            } else emptyList()
            val points = side?.let { (it + footIndices) }?.map { index ->
                val joint = joints!![index]
                (joint.x() * width).toDouble() to (joint.y() * height).toDouble()
            }
            val wasReady = countdown.started
            var inStartPosition = false
            val before = reps
            val knee = if (exercise == LiveExercise.SQUAT) points?.let(SquatTracker::kneeAngle) else null
            val measurement = if (exercise != LiveExercise.SQUAT) points?.let { exercise.measure(it, width) } else null
            val feedback = if (exercise == LiveExercise.SQUAT) {
                val squat = if (knee == null || points == null) {
                    tracker.pause()
                    if (!temporaryLoss) tracker.reset() else SquatFeedback("Tracking paused", exercise.framing)
                } else {
                    tracker.observe(knee, time, points, footIndices.isNotEmpty())
                }
                inStartPosition = squat.phase == "Standing" && squat.atTarget && !squat.heelLift
                if (!wasReady && squat.phase in listOf("Descending", "At depth", "Rising")) tracker.reset()
                squat
            } else {
                if (measurement == null) {
                    if (!temporaryLoss) endpoints.reset() else endpoints.observe(null)
                    SquatFeedback("Find position", exercise.framing)
                } else {
                    inStartPosition = measurement.atStart == true
                    if (wasReady || inStartPosition) endpoints.observe(measurement.atStart)
                    val hint = when {
                        !endpoints.started -> "Start at ${exercise.endpoints[0].lowercase()}."
                        endpoints.reachedOpposite -> "${exercise.endpoints[1]} reached. Return to ${exercise.endpoints[2].lowercase()}."
                        else -> "Start detected. Reach ${exercise.endpoints[1].lowercase()}."
                    }
                    SquatFeedback(measurement.phase, "${measurement.cue}  •  $hint", atTarget = measurement.atStart != null)
                }
            }
            // Floor poses can flicker between endpoints even when framing is usable.
            val floorExercise = exercise == LiveExercise.PUSH_UP || exercise == LiveExercise.SIT_UP
            val canStart = if (floorExercise) {
                points != null && feedback.phase != "Find position"
            } else inStartPosition
            val remaining = countdown.observe(canStart, time, tolerateLoss = temporaryLoss && floorExercise)
            val count = reps
            val completed = wasReady && count > before
            if (exercise == LiveExercise.SQUAT && (feedback.phase != "Standing" || completed)) {
                if (feedback.heelAngle == null) heelUnclearInRep = true
                if (feedback.heelLift) {
                    heelRiseInRep = maxOf(heelRiseInRep ?: 0.0, checkNotNull(feedback.heelAngle))
                }
            }
            val heelReview = heelRiseInRep
            val heelUnclear = heelUnclearInRep
            if (feedback.phase == "Standing" || feedback.phase == "Calibrating") {
                heelRiseInRep = null
                heelUnclearInRep = false
            }
            if (diagnostics.enabled) {
                val usable = knee != null || measurement != null
                val state = "phase=${feedback.phase.replace(' ', '_')} usable=$usable " +
                    "chain=${side?.firstOrNull() ?: "none"} countdown=${remaining ?: "waiting"} " +
                    "startSeen=${endpoints.started} targetSeen=${endpoints.reachedOpposite} reps=$count " +
                    "heelLift=${feedback.heelLift}"
                val missing = if (joints == null) "pose_absent" else if (side == null) {
                    exercise.chains.joinToString("/") { chain ->
                        chain.filterNot { jointUsable(joints[it], visibility) }.joinToString(",").ifEmpty { "none" }
                    }
                } else "none"
                val details = "missingLandmarks=$missing heldSide=$temporaryLoss " +
                    if (exercise == LiveExercise.SQUAT) {
                        "kneeDeg=${knee?.let(Math::round)} footVisible=${footIndices.isNotEmpty()} " +
                            "heelDeltaDeg=${feedback.heelAngle?.let(Math::round)}"
                    } else "measurement=${measurement?.cue ?: "unavailable"}"
                diagnostics.pose(time, inferenceMillis, usable, state, details)
                if (completed) diagnostics.event("event=rep_completed rep=$count heelLift=${heelReview != null} heelUnclear=$heelUnclear")
            }
            if (completed) running = false
            runOnUiThread {
                try {
                    if (!isFinishing && !isDestroyed && !paused && !reviewing && lifecycle.currentState.isAtLeast(androidx.lifecycle.Lifecycle.State.STARTED)) {
                        val target = preview.sensorToViewTransform
                        val projected = if (mappingValid && target != null && points != null) {
                            points.flatMap { listOf(it.first.toFloat(), it.second.toFloat()) }.toFloatArray().also {
                                uprightToBuffer.mapPoints(it)
                                bufferToSensor.mapPoints(it)
                                target.mapPoints(it)
                            }
                        } else null
                        if (diagnostics.enabled) {
                            val overlay = when {
                                points == null -> "no_pose"
                                !mappingValid -> "invalid_sensor_mapping"
                                target == null -> "preview_not_ready"
                                projected != null && projected.indices.any { index ->
                                    val limit = if (index % 2 == 0) preview.width else preview.height
                                    projected[index] !in 0f..limit.toFloat()
                                } -> "outside_preview"
                                else -> "mapped"
                            }
                            if (overlay != previousOverlay) {
                                diagnostics.event("event=overlay status=$overlay rotation=$rotation " +
                                    "input=${width}x$height preview=${preview.width}x${preview.height}")
                                previousOverlay = overlay
                            }
                        }
                        poseOverlay.show(projected, feedback, showGuide = !wasReady || projected == null,
                            countdownNumber = remaining.takeUnless { wasReady })
                        displayedReps = count
                        repLabel.text = "$count reps"
                        val tracking = points != null && feedback.phase != "Find position"
                        if (!wasReady) {
                            updateCountdown(remaining)
                            return@runOnUiThread
                        }
                        analyzedFrames++
                        if (tracking) trackedFrames++
                        if (!tracking && wasTracking) trackingInterruptions++
                        wasTracking = tracking
                        val alert = if (!feedback.heelLift) textColor else if (lightTheme) Color.rgb(169, 48, 45) else Color.rgb(255, 153, 151)
                        cue.setTextColor(alert)
                        if (completed) {
                            reviewing = true
                            stopActiveTime()
                            if (heelReview != null) correctionReps.add(count)
                            else if (heelUnclear) unclearHeelReps.add(count)
                            headline.text = "Rep $count complete"
                            val sequence = exercise.endpoints.joinToString(" → ")
                            val review = when {
                                heelReview != null -> "Heel lift detected (+${Math.round(heelReview)}°). Keep your heel down on the next rep."
                                heelUnclear -> "Heel position could not be confirmed throughout this rep."
                                exercise == LiveExercise.SQUAT -> "No sustained heel lift detected."
                                else -> "Both endpoints detected."
                            }
                            cue.text = "$sequence\n$review"
                            pauseButton.text = "Continue"
                            if (audible) {
                                val played = voice?.announceRep(count) == true
                                diagnostics.event("event=audio kind=rep rep=$count accepted=$played")
                                lastSpokenAt = SystemClock.elapsedRealtime()
                            }
                        } else {
                            headline.text = feedback.phase
                            cue.text = if (exercise == LiveExercise.SQUAT && feedback.phase !in listOf("Calibrating", "Tracking paused") &&
                                feedback.heelAngle == null) "${feedback.cue} Heel tracking unclear." else feedback.cue
                            playCue(feedback)
                        }
                    }
                } finally { framePending.set(false) }
            }
        } catch (error: Exception) {
            diagnostics.failure("analyze", error)
            framePending.set(false)
            running = false
            runOnUiThread { if (!isDestroyed) showFailure("Pose tracking could not start or continue.") }
        } finally {
            frame.close()
        }
    }

    private fun jointUsable(joint: com.google.mediapipe.tasks.components.containers.NormalizedLandmark, visibility: Float) =
        joint.visibility().orElse(0f) >= visibility &&
            joint.x() >= 0 && joint.x() < 1 && joint.y() >= 0 && joint.y() < 1

    private inner class PoseOverlay : View(this@LiveSquatActivity) {
        private val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { strokeWidth = dp(3).toFloat() }
        private var points: FloatArray? = null
        private var feedback: SquatFeedback? = null

        private var guide = true
        private var countdownNumber: Int? = null

        fun show(frame: FloatArray?, state: SquatFeedback? = null, showGuide: Boolean = true,
                 countdownNumber: Int? = null) {
            guide = showGuide
            this.countdownNumber = countdownNumber
            points = frame
            feedback = state
            invalidate()
        }

        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            if (guide) drawGuide(canvas)
            val frame = points ?: return
            val state = feedback ?: return
            val count = frame.size / 2
            for (index in 0 until count - 1) {
                if (exercise == LiveExercise.JUMPING_JACK && index >= 3) continue
                paint.color = when {
                    exercise == LiveExercise.SQUAT && index >= 3 -> when {
                        state.heelLift -> Color.rgb(224, 68, 64)
                        state.heelAngle != null -> Color.rgb(61, 209, 111)
                        else -> Color.rgb(255, 190, 76)
                    }
                    state.atTarget -> Color.rgb(61, 209, 111)
                    else -> Color.rgb(255, 190, 76)
                }
                canvas.drawLine(frame[index * 2], frame[index * 2 + 1], frame[index * 2 + 2], frame[index * 2 + 3], paint)
            }
            paint.color = Color.WHITE
            for (index in 0 until count) {
                canvas.drawCircle(frame[index * 2], frame[index * 2 + 1], dp(3).toFloat(), paint)
            }
        }
        private fun drawGuide(canvas: Canvas) {
            val wide = exercise == LiveExercise.PUSH_UP || exercise == LiveExercise.SIT_UP
            val top = height * if (wide) 0.32f else 0.08f
            val bottom = height * if (wide) 0.85f else 0.92f
            val left = width * 0.08f
            val right = width * 0.92f
            val corner = dp(22).toFloat()
            paint.color = Color.rgb(190, 154, 255)
            paint.style = Paint.Style.STROKE
            val path = android.graphics.Path().apply {
                moveTo(left, top + corner); lineTo(left, top); lineTo(left + corner, top)
                moveTo(right - corner, top); lineTo(right, top); lineTo(right, top + corner)
                moveTo(left, bottom - corner); lineTo(left, bottom); lineTo(left + corner, bottom)
                moveTo(right - corner, bottom); lineTo(right, bottom); lineTo(right, bottom - corner)
            }
            canvas.drawPath(path, paint)
            paint.style = Paint.Style.FILL
            countdownNumber?.let { number ->
                val centerX = width / 2f
                val centerY = (top + bottom) / 2
                val radius = dp(38).toFloat()
                paint.color = Color.argb(215, 19, 24, 35)
                canvas.drawOval(RectF(centerX - radius, centerY - radius, centerX + radius, centerY + radius), paint)
                paint.color = Color.WHITE
                paint.textSize = dp(33).toFloat()
                paint.textAlign = Paint.Align.CENTER
                canvas.drawText(if (number == 0) "Go" else number.toString(), centerX,
                    centerY - (paint.ascent() + paint.descent()) / 2, paint)
            }
        }
    }

    private fun updateCountdown(remaining: Int?) {
        cue.setTextColor(textColor)
        when (remaining) {
            null -> {
                headline.text = "Find your starting position"
                cue.text = exercise.framing
                if (announcedCountdown != null && audible) voice?.stop()
                if (audible && voiceButton.isEnabled) playClip(R.raw.coach_framing)
            }
            0 -> {
                headline.text = "Go"
                cue.text = "Start your first rep."
                sessionReady = true
                startActiveTime()
            }
            else -> {
                headline.text = "Starting in $remaining"
                cue.text = "Hold your position."
            }
        }
        if (audible && remaining != null && remaining != announcedCountdown) {
            val clip = when (remaining) {
                3 -> R.raw.coach_countdown_3
                2 -> R.raw.coach_countdown_2
                1 -> R.raw.coach_countdown_1
                else -> startCue()
            }
            playVoice(clip, "countdown")
            lastSpokenAt = SystemClock.elapsedRealtime()
        }
        announcedCountdown = remaining
    }

    private fun startCue() = when (exercise) {
        LiveExercise.SQUAT -> R.raw.coach_countdown_go
        LiveExercise.PUSH_UP -> R.raw.coach_push_start
        LiveExercise.SIT_UP -> R.raw.coach_sit_start
        LiveExercise.PULL_UP -> R.raw.coach_pull_start
        LiveExercise.JUMPING_JACK -> R.raw.coach_jack_start
    }

    private fun playCue(feedback: SquatFeedback) {
        if (!audible) return
        val clip = when {
            feedback.phase == "Find position" || feedback.phase == "Tracking paused" -> R.raw.coach_framing
            feedback.heelLift -> R.raw.coach_heel_down
            feedback.phase == "At depth" -> R.raw.coach_squat_depth
            feedback.phase == "Standing" -> R.raw.coach_squat_ready
            feedback.phase == "Top" -> R.raw.coach_push_top
            feedback.phase == "Bottom" -> R.raw.coach_push_bottom
            feedback.phase == "Down" -> R.raw.coach_sit_down
            feedback.phase == "Hang" -> R.raw.coach_pull_hang
            feedback.phase == "Up" && exercise == LiveExercise.PULL_UP -> R.raw.coach_pull_up
            feedback.phase == "Up" -> R.raw.coach_sit_up
            feedback.phase == "Closed" -> R.raw.coach_jack_closed
            feedback.phase == "Open" -> R.raw.coach_jack_open
            else -> return
        }
        playClip(clip)
    }

    private fun playClip(clip: Int) {
        val now = SystemClock.elapsedRealtime()
        if (clip == lastSpoken || now - lastSpokenAt < 1500) return
        if (playVoice(clip, "cue")) {
            lastSpoken = clip
            lastSpokenAt = now
        } else {
            voiceStatus.text = "Voice playback is unavailable."
            voiceStatus.visibility = View.VISIBLE
        }
    }

    private fun playVoice(clip: Int, kind: String): Boolean {
        val played = voice?.play(clip) == true
        if (diagnostics.enabled) {
            diagnostics.event("event=audio kind=$kind clip=${resources.getResourceEntryName(clip)} accepted=$played")
        }
        return played
    }

    private fun pauseTracking() {
        diagnostics.event("event=pause")
        paused = true
        running = false
        poseOverlay.show(null)
        pauseButton.text = "Resume"
        headline.text = "Paused"
        stopActiveTime()
        wasTracking = false
        voice?.stop()
    }

    private fun resumeTracking() {
        diagnostics.event("event=resume afterRep=$reviewing")
        paused = false
        reviewing = false
        pauseButton.text = "Pause"
        headline.text = "Finding position"
        lastSpoken = 0
        wasTracking = false
        startActiveTime()
        worker.execute {
            resetTracking()
            runOnUiThread {
                if (lifecycle.currentState.isAtLeast(androidx.lifecycle.Lifecycle.State.STARTED)
                    && !paused && !reviewing && !isFinishing) running = true
            }
        }
    }

    private fun resetTracking() {
        trackedSide = null
        lastValidPoseAt = null
        tracker.reset()
        endpoints.reset()
        countdown.resetPending()
        heelRiseInRep = null
        heelUnclearInRep = false
    }

    private fun showFailure(message: String) {
        stopActiveTime()
        headline.text = "Live Form Check unavailable"
        cue.text = message
        pauseButton.isEnabled = false
        analysis?.clearAnalyzer()
    }

    private fun finishSession() {
        running = false
        stopActiveTime()
        diagnostics.event("event=session_finish reps=$displayedReps activeMs=$activeMillis " +
            "tracked=$trackedFrames analyzed=$analyzedFrames interruptions=$trackingInterruptions")
        setResult(RESULT_OK, Intent()
            .putExtra("reps", displayedReps)
            .putExtra("seconds", (activeMillis / 1000).toInt())
            .putExtra("trackedFrames", trackedFrames)
            .putExtra("analyzedFrames", analyzedFrames)
            .putExtra("trackingInterruptions", trackingInterruptions)
            .putExtra("correctionReps", correctionReps.toIntArray())
            .putExtra("unclearHeelReps", unclearHeelReps.toIntArray()))
        finish()
    }

    override fun onStart() {
        super.onStart()
        if (!paused && !reviewing) running = true
        if (::pauseButton.isInitialized) startActiveTime()
    }

    override fun onStop() {
        running = false
        worker.execute { resetTracking() }
        stopActiveTime()
        wasTracking = false
        voice?.stop()
        super.onStop()
    }

    override fun onDestroy() {
        analysis?.clearAnalyzer()
        worker.execute { landmarker?.close() }
        worker.shutdown()
        voice?.close()
        super.onDestroy()
    }

    private fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()
}
