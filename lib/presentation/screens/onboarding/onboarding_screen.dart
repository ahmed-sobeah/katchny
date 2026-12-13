import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/assets_manger.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/presentation/screens/widgets/auth_back_button.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _pageController;
  int _page = 0;

  final List<({String image, String title, String description})> _pages =
      const [
    (
      image: AssetsManger.onboarding1,
      title: StringsManger.onboarding1Title,
      description: StringsManger.onboarding1Desc,
    ),
    (
      image: AssetsManger.onboarding2,
      title: StringsManger.onboarding2Title,
      description: StringsManger.onboarding2Desc,
    ),
  ];

  bool get _isLast => _page == _pages.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateTo(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(StringsManger.onboardingSeenKey, true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, RoutesManger.signIn);
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final bool active = index == _page;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: REdgeInsets.symmetric(horizontal: 3),
          width: active ? 24.w : 8.w,
          height: 8.h,
          decoration: BoxDecoration(
            color: active ? context.palette.primary : context.palette.faded,
            borderRadius: BorderRadius.circular(8.r),
          ),
        );
      }),
    );
  }

  Widget _buildPage(({String image, String title, String description}) item) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 16.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: Image.asset(
              item.image,
              width: 260.w,
              height: 340.h,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(height: 16.h),
          _buildDots(),
          SizedBox(height: 32.h),
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: AppStyles.onboardingTitle(context),
          ),
          SizedBox(height: 12.h),
          Text(
            item.description,
            textAlign: TextAlign.center,
            style: AppStyles.subtitle(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: Padding(
          padding: REdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              SizedBox(height: 16.h),
              SizedBox(
                height: 40.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _page == 0
                        ? SizedBox(width: 40.r)
                        : AuthBackButton(
                            onPressed: () => _animateTo(_page - 1)),
                    TextButton(
                      onPressed: _finish,
                      child: Text(StringsManger.skip,
                          style: AppStyles.link(context)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) => _buildPage(_pages[index]),
                ),
              ),
              PrimaryButton(
                label: _isLast ? StringsManger.getStarted : StringsManger.next,
                onPressed: _isLast ? _finish : () => _animateTo(_page + 1),
              ),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }
}
