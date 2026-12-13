import 'package:katchny/core/utils/assets_manger.dart';
import 'package:katchny/presentation/screens/widgets/catalog_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/database_manger/model/coach_dm.dart';

class CoachListingCard extends StatelessWidget {
  const CoachListingCard(
      {super.key, required this.coach, required this.onOpen});

  final CoachDm coach;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final initials = coach.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
    final placeholder = ColoredBox(
      color: const Color(0xFF231744),
      child: Center(
        child: Text(initials,
            style: AppStyles.screenTitle(context)
                .copyWith(fontSize: 36.sp, color: ColorsManger.white)),
      ),
    );

    return Material(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(12.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.18,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CatalogPhoto(
                    remoteUrl: coach.photoUrl,
                    assetPath: AssetsManger.coachPhoto(coach.id),
                    placeholder: placeholder,
                  ),
                  if (coach.isDemo)
                    Positioned(
                      left: 8.w,
                      top: 8.h,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.palette.background,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Padding(
                          padding:
                              REdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Text('Demo',
                              style: AppStyles.subtitle(context)
                                  .copyWith(fontSize: 10.sp)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: REdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(coach.name,
                      style: AppStyles.label(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text(coach.specialty,
                      style:
                          AppStyles.subtitle(context).copyWith(fontSize: 12.sp),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  SizedBox(height: 6.h),
                  Row(children: [
                    Icon(Icons.place_outlined,
                        color: context.palette.grey, size: 13.r),
                    SizedBox(width: 4.w),
                    Expanded(
                        child: Text(coach.location,
                            style: AppStyles.subtitle(context)
                                .copyWith(fontSize: 11.sp),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis)),
                  ]),
                  SizedBox(height: 7.h),
                  Divider(color: context.palette.border, height: 1),
                  SizedBox(height: 6.h),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6.w,
                    children: [
                      if (coach.rateEgp != null)
                        Text('${coach.rateEgp} EGP',
                            style: AppStyles.subtitle(context)
                                .copyWith(fontSize: 11.sp)),
                      TextButton(
                        onPressed: onOpen,
                        style: TextButton.styleFrom(
                          backgroundColor: context.palette.primary,
                          foregroundColor: ColorsManger.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r)),
                          padding: REdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                        ),
                        child: Text(coach.isDemo ? 'View' : 'Book',
                            style: AppStyles.label(context)
                                .copyWith(fontSize: 11.sp)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
