import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:katchny/presentation/screens/widgets/age_wheel.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/gender_card.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:katchny/presentation/screens/widgets/radio_option_tile.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  String _gender = 'male';
  int _age = 22;
  String _level = 'beginner';
  bool _loading = false;

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      final ref = FirebaseFirestore.instance
          .collection(UserDm.collectionName)
          .doc(user.uid);
      await ref.update({
        'gender': _gender,
        'age': _age,
        'fitness_level': _level,
      });
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        RoutesManger.splash,
        (route) => false,
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, e.message ?? StringsManger.somethingWrong);
    } catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, StringsManger.somethingWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildDivider() =>
      Divider(color: context.palette.border, height: 48.h, thickness: 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: REdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    Text(
                      StringsManger.personalInformation,
                      style: AppStyles.label(context).copyWith(fontSize: 16.sp),
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      StringsManger.whatIsYourGender,
                      style: AppStyles.title(context),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: GenderCard(
                            label: StringsManger.female,
                            icon: Icons.female,
                            selected: _gender == 'female',
                            onTap: () => setState(() => _gender = 'female'),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: GenderCard(
                            label: StringsManger.male,
                            icon: Icons.male,
                            selected: _gender == 'male',
                            onTap: () => setState(() => _gender = 'male'),
                          ),
                        ),
                      ],
                    ),
                    _buildDivider(),
                    Text(StringsManger.howOldAreYou,
                        style: AppStyles.title(context)),
                    SizedBox(height: 16.h),
                    AgeWheel(
                      age: _age,
                      onChanged: (value) => setState(() => _age = value),
                    ),
                    _buildDivider(),
                    Text(
                      StringsManger.currentFitnessLevel,
                      style: AppStyles.title(context),
                    ),
                    SizedBox(height: 12.h),
                    RadioOptionTile(
                      title: StringsManger.beginner,
                      subtitle: StringsManger.beginnerDesc,
                      selected: _level == 'beginner',
                      onTap: () => setState(() => _level = 'beginner'),
                    ),
                    RadioOptionTile(
                      title: StringsManger.intermediate,
                      subtitle: StringsManger.intermediateDesc,
                      selected: _level == 'intermediate',
                      onTap: () => setState(() => _level = 'intermediate'),
                    ),
                    RadioOptionTile(
                      title: StringsManger.advanced,
                      subtitle: StringsManger.advancedDesc,
                      selected: _level == 'advanced',
                      onTap: () => setState(() => _level = 'advanced'),
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),
            Padding(
              padding: REdgeInsets.all(16),
              child: PrimaryButton(
                label: StringsManger.continueText,
                isLoading: _loading,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
