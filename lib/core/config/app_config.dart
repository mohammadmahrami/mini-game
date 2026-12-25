/// Central application and GitHub Releases configuration for Mini Game.
///
/// To rename the GitHub repository later (e.g., to `mini-game`), update
/// [githubRepo] below. GitHub automatically redirects old repository URLs
/// for API requests as long as the repository is not deleted, and updating
/// this single constant keeps future builds pointing directly to the new URL.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Mini Game';
  static const String appVersion = '1.4.0';
  static const String appVersionFa = '۱.۴.۰';
  static const String creatorNameFa = 'محمد محرمی';
  static const String creatorNameEn = 'Mohammad Moharrami';

  static const String githubOwner = 'mohammadmahrami';
  static const String githubRepo = 'takht-e-jamshid';

  static String get latestReleaseApiUrl =>
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  static String get latestReleaseWebUrl =>
      'https://github.com/$githubOwner/$githubRepo/releases/latest';
}
