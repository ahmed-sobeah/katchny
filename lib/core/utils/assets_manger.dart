class AssetsManger {
  static const String base = 'assets/images/';
  static const String logo = '${base}logo.png';
  static const String onboarding1 = '${base}onboarding_1.png';
  static const String onboarding2 = '${base}onboarding_2.png';
  static const String facebook = '${base}facebook.png';
  static const String google = '${base}google.png';
  static const String apple = '${base}apple.png';

  static const _catalogSports = {
    'boxing',
    'football',
    'yoga',
    'swimming',
    'gymnastics'
  };

  static String? sportPhoto(String id) =>
      _catalogSports.contains(id) ? '${base}sport-$id.png' : null;

  static String? coachPhoto(String id) {
    if (!id.startsWith('demo-')) return null;
    final sport = id.substring(5);
    return _catalogSports.contains(sport) ? '${base}coach-$sport.png' : null;
  }
}
