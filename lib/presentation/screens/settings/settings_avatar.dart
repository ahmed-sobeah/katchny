import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:katchny/presentation/screens/widgets/catalog_photo.dart';

class SettingsAvatar extends StatelessWidget {
  const SettingsAvatar(
      {super.key, required this.profile, this.onPhotoTap, this.preview});

  final UserDm profile;
  final VoidCallback? onPhotoTap;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final name = profile.fullName;
    return SizedBox.square(
      dimension: 108.r,
      child: Stack(
        children: [
          Positioned.fill(
              child: ClipOval(
            child: preview ??
                CatalogPhoto(
                  remoteUrl: profile.photoUrl ?? '',
                  assetPath: null,
                  placeholder: ColoredBox(
                    color: context.palette.card,
                    child: Center(
                        child: Text(
                            name.isEmpty
                                ? 'K'
                                : name.characters.first.toUpperCase(),
                            style: AppStyles.screenTitle(context))),
                  ),
                ),
          )),
          if (onPhotoTap != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: IconButton.filled(
                tooltip: 'Change profile image',
                onPressed: onPhotoTap,
                style: IconButton.styleFrom(
                    backgroundColor: context.palette.card,
                    foregroundColor: ColorsManger.white),
                icon: Icon(Icons.photo_camera_outlined, size: 17.r),
              ),
            ),
        ],
      ),
    );
  }
}
