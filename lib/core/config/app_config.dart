/// Central application and GitHub Releases configuration for Mini Game.
///
/// Android `applicationId` intentionally stays `com.takhteh.persian_backgammon`
/// and the permanent release keystore secrets stay `TAKHTEH_KEYSTORE_*` so
/// existing v1.5.0+ users continue receiving seamless in-place updates.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Mini Game';
  static const String appVersion = '2.0.0';
  static const String appVersionFa = '2.0.0';
  static const String creatorNameFa = 'محمد محرمی';
  static const String creatorNameEn = 'Mohammad Moharrami';

  static const String githubOwner = 'mohammadmahrami';
  static const String githubRepo = 'mini-game';

  static String get latestReleaseApiUrl =>
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  static String get latestReleaseWebUrl =>
      'https://github.com/$githubOwner/$githubRepo/releases/latest';

  static String get webAppUrl => 'https://$githubOwner.github.io/$githubRepo/';

  static String get announcementsJsonUrl =>
      'https://raw.githubusercontent.com/$githubOwner/$githubRepo/main/announcements.json';
}
