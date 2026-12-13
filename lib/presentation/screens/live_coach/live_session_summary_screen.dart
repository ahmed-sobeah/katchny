import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/presentation/screens/widgets/detail_panel.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';

class LiveSessionSummaryScreen extends StatelessWidget {
  const LiveSessionSummaryScreen({
    super.key,
    required this.exercise,
    required this.isSquat,
    required this.stats,
  });

  final String exercise;
  final bool isSquat;
  final Map<String, Object?> stats;

  @override
  Widget build(BuildContext context) {
    final reps = (stats['reps'] as int?) ?? 0;
    final time = Duration(seconds: (stats['seconds'] as int?) ?? 0);
    final duration =
        '${time.inMinutes}:${(time.inSeconds % 60).toString().padLeft(2, '0')}';
    final analyzed = (stats['analyzedFrames'] as int?) ?? 0;
    final tracked = (stats['trackedFrames'] as int?) ?? 0;
    final tracking =
        analyzed == 0 ? '—' : '${(100 * tracked / analyzed).round()}%';
    final interruptions = (stats['trackingInterruptions'] as int?) ?? 0;
    final corrections =
        (stats['correctionReps'] as Iterable?)?.whereType<int>().toSet() ??
            <int>{};
    final unclearHeel =
        (stats['unclearHeelReps'] as Iterable?)?.whereType<int>().toSet() ??
            <int>{};
    final heelLift = corrections.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Session Summary')),
      body: SafeArea(
        child: ListView(
          padding: REdgeInsets.fromLTRB(20, 12, 20, 20),
          children: [
            DetailPanel(
              child: Column(children: [
                Icon(Icons.check_circle_outline,
                    color: context.palette.accent, size: 46.r),
                SizedBox(height: 10.h),
                Text('Session complete', style: AppStyles.screenTitle(context)),
                SizedBox(height: 4.h),
                Text(exercise, style: AppStyles.subtitle(context)),
                SizedBox(height: 12.h),
              ]),
            ),
            SizedBox(height: 14.h),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _metric(context, '$reps', 'Completed reps')),
              SizedBox(width: 10.w),
              Expanded(child: _metric(context, duration, 'Active time')),
            ]),
            SizedBox(height: 14.h),
            Text('Tracking', style: AppStyles.title(context)),
            SizedBox(height: 8.h),
            DetailPanel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Usable pose frames  $tracking',
                        style: AppStyles.label(context)),
                    SizedBox(height: 6.h),
                    Text('Tracking interruptions  $interruptions',
                        style: AppStyles.subtitle(context)),
                    if (analyzed == 0) ...[
                      SizedBox(height: 6.h),
                      Text('No frames were analyzed in this session.',
                          style: AppStyles.subtitle(context)),
                    ],
                  ]),
            ),
            if (isSquat && reps > 0) ...[
              SizedBox(height: 14.h),
              Text('Squat feedback', style: AppStyles.title(context)),
              SizedBox(height: 8.h),
              DetailPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          'Heel lift flagged in $heelLift of $reps completed reps',
                          style: AppStyles.label(context)),
                      if (unclearHeel.isNotEmpty) ...[
                        SizedBox(height: 6.h),
                        Text(
                            'Heel tracking unclear in ${unclearHeel.length} reps',
                            style: AppStyles.subtitle(context)),
                      ],
                      if (heelLift > 0) ...[
                        SizedBox(height: 6.h),
                        Text(
                            'On your next set, focus on keeping the tracked heel down.',
                            style: AppStyles.subtitle(context)),
                      ],
                    ]),
              ),
            ],
            if (reps > 0) ...[
              SizedBox(height: 16.h),
              Text('Rep-by-rep breakdown', style: AppStyles.title(context)),
              SizedBox(height: 8.h),
              for (var rep = 1; rep <= reps; rep++)
                Padding(
                  padding: REdgeInsets.only(bottom: 8),
                  child: DetailPanel(
                    child: Row(children: [
                      Icon(
                        (corrections.contains(rep) || unclearHeel.contains(rep))
                            ? Icons.info_outline
                            : Icons.check_circle_outline,
                        color: (corrections.contains(rep) ||
                                unclearHeel.contains(rep))
                            ? context.palette.warning
                            : context.palette.success,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text('Rep $rep', style: AppStyles.label(context)),
                            Text(
                              corrections.contains(rep)
                                  ? 'Heel lift detected'
                                  : unclearHeel.contains(rep)
                                      ? 'Heel tracking unclear'
                                      : isSquat
                                          ? 'No heel-lift cue recorded'
                                          : 'Tracked endpoints completed',
                              style: AppStyles.subtitle(context),
                            ),
                          ])),
                    ]),
                  ),
                ),
            ],
            SizedBox(height: 24.h),
            PrimaryButton(
                label: 'Back to setup',
                onPressed: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  Widget _metric(BuildContext context, String value, String caption) {
    return DetailPanel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: AppStyles.screenTitle(context)),
        SizedBox(height: 6.h),
        Text(caption, style: AppStyles.subtitle(context)),
      ]),
    );
  }
}
