import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/assets_manger.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/database_manger/model/coach_dm.dart';
import 'package:katchny/presentation/screens/widgets/catalog_photo.dart';

class HomeCoachCard extends StatelessWidget {
  const HomeCoachCard({super.key, required this.coach, required this.onOpen});

  final CoachDm coach;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final rate = coach.rateEgp;
    return Material(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(12.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: REdgeInsets.all(8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: SizedBox(
                  width: 68.w,
                  height: 72.h,
                  child: CatalogPhoto(
                    remoteUrl: coach.photoUrl,
                    assetPath: AssetsManger.coachPhoto(coach.id),
                    placeholder: ColoredBox(
                      color: context.palette.field,
                      child: Icon(Icons.person_outline,
                          color: context.palette.grey),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(coach.name, style: AppStyles.label(context)),
                    SizedBox(height: 2.h),
                    Text(coach.specialty,
                        style: AppStyles.subtitle(context)
                            .copyWith(fontSize: 11.sp)),
                    if (coach.location.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(coach.location,
                          style: AppStyles.subtitle(context)
                              .copyWith(fontSize: 11.sp)),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (rate != null)
                    Text('$rate EGP/session',
                        style: AppStyles.subtitle(context)
                            .copyWith(fontSize: 10.sp)),
                  TextButton(
                    onPressed: onOpen,
                    style: TextButton.styleFrom(
                      backgroundColor: context.palette.primary,
                      foregroundColor: ColorsManger.white,
                      padding:
                          REdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6.r)),
                    ),
                    child: Text(coach.isDemo ? 'View demo' : 'Book now',
                        style:
                            AppStyles.label(context).copyWith(fontSize: 11.sp)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
