package com.example.katchny

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var session: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "katchny/live_coach")
            .setMethodCallHandler { call, result ->
                when {
                    call.method != "startExercise" -> result.notImplemented()
                    LiveExercise.fromId(call.argument<String>("exercise")) == null ->
                        result.error("unknown_exercise", "Choose a supported exercise.", null)
                    session != null -> result.error("busy", "A session is already open.", null)
                    else -> {
                        session = result
                        startActivityForResult(
                            Intent(this, LiveSquatActivity::class.java)
                                .putExtra("exercise", call.argument<String>("exercise"))
                                .putExtra("lightTheme", call.argument<Boolean>("lightTheme") == true),
                            4061,
                        )
                    }
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 4061) return
        session?.success(if (resultCode == RESULT_OK && data != null) mapOf(
            "reps" to data.getIntExtra("reps", 0),
            "seconds" to data.getIntExtra("seconds", 0),
            "trackedFrames" to data.getIntExtra("trackedFrames", 0),
            "analyzedFrames" to data.getIntExtra("analyzedFrames", 0),
            "trackingInterruptions" to data.getIntExtra("trackingInterruptions", 0),
            "unclearHeelReps" to (data.getIntArrayExtra("unclearHeelReps") ?: intArrayOf()),
            "correctionReps" to (data.getIntArrayExtra("correctionReps") ?: intArrayOf()),
        ) else null)
        session = null
    }
}
