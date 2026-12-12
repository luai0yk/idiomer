class AppConstants {
  AppConstants._();

  static const String fontFamily = 'NotoSansArabic';

  static const int maxNameLength = 50;
  static const int quizQuestionCount = 8;

  static const String appUrl = 'https://idiomer-dev-luai0yk.web.app';

  // About & Support
  static const String privacyPolicyUrl = '$appUrl/privacy-policy';
  static const String githubRepoOwner = 'luai0yk';
  static const String githubRepoName = 'idiomer';
  static const String sourceCodeUrl =
      'https://github.com/$githubRepoOwner/$githubRepoName';
  static const String githubLatestReleaseApiUrl =
      'https://api.github.com/repos/$githubRepoOwner/$githubRepoName/releases/latest';
  static const Duration updateCheckInterval = Duration(hours: 6);
  static const String feedbackEmail = 'luai0yk@gmail.com';
}
