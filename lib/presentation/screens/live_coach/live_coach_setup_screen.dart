import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/presentation/screens/live_coach/live_session_summary_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/presentation/screens/widgets/detail_panel.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';

class LiveCoachSetupScreen extends StatefulWidget {
  const LiveCoachSetupScreen({super.key});

  @override
  State<LiveCoachSetupScreen> createState() => _LiveCoachSetupScreenState();
}

class _LiveCoachSetupScreenState extends State<LiveCoachSetupScreen> {
  static const _camera = MethodChannel('katchny/live_coach');
  static const _exercises = [
    (
      'squat',
      'Squat',
      'Stand side-on with your full body and feet visible. Keep your heels flat during calibration.'
    ),
    (
      'push-up',
      'Push-up',
      'Place your phone low and side-on. Keep one shoulder, elbow, and wrist visible. Start at the top.'
    ),
    (
      'sit-up',
      'Sit-up',
      'Place your phone low and side-on. Keep one shoulder and hip visible. Start lying down.'
    ),
    (
      'pull-up',
      'Pull-up',
      'Keep one shoulder, elbow, and wrist visible from the hang to the top. Start hanging.'
    ),
    (
      'jumping-jack',
      'Jumping jack',
      'Face the camera and keep your hands and feet visible. Start with hands down and feet together.'
    ),
  ];
  var _exercise = _exercises.first;
  bool _opening = false;

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _start() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final summary =
          await _camera.invokeMapMethod<String, Object?>('startExercise', {
        'exercise': _exercise.$1,
        'lightTheme': Theme.of(context).brightness == Brightness.light
      });
      if (!mounted || summary == null) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (context) => LiveSessionSummaryScreen(
            exercise: _exercise.$2,
            isSquat: _exercise.$1 == 'squat',
            stats: summary,
          ),
        ),
      );
    } on PlatformException {
      if (mounted) {
        ErrorDialog.show(context, 'Could not start Live Form Check.');
      }
    } on MissingPluginException {
      if (mounted) {
        ErrorDialog.show(
            context, 'Rebuild the Android app to open the camera.');
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Form Check')),
      body: SafeArea(
        child: ListView(padding: REdgeInsets.all(20), children: [
          DetailPanel(
            child: Column(children: [
              Icon(Icons.center_focus_weak,
                  color: context.palette.accent, size: 54.r),
              SizedBox(height: 14.h),
              Text('Get your camera ready', style: AppStyles.title(context)),
              SizedBox(height: 8.h),
              Text(
                _exercise.$3,
                textAlign: TextAlign.center,
                style: AppStyles.subtitle(context),
              ),
            ]),
          ),
          SizedBox(height: 24.h),
          Text('Choose an exercise', style: AppStyles.title(context)),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final exercise in _exercises)
                ChoiceChip(
                  label: Text(exercise.$2),
                  labelStyle: _exercise == exercise
                      ? TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary)
                      : null,
                  selectedColor: context.palette.primary,
                  checkmarkColor: Theme.of(context).colorScheme.onPrimary,
                  selected: _exercise == exercise,
                  onSelected: _opening
                      ? null
                      : (_) => setState(() => _exercise = exercise),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            _exercise.$1 == 'squat'
                ? 'Live depth and heel-position cues.'
                : 'Rep counting and movement landmarks.',
            style: AppStyles.subtitle(context),
          ),
          SizedBox(height: 24.h),
          if (!_supported)
            const DetailPanel(
                child: Text(
                    'Live camera coaching is currently available on Android.'))
          else
            PrimaryButton(
                label: 'Start camera', onPressed: _start, isLoading: _opening),
        ]),
      ),
    );
  }
}
