/// Central application and GitHub Releases configuration for Mini Game.
///
/// Repo Rename Checklist (`takht-e-jamshid` -> `mini-game`):
///   1. Rename repository in GitHub Settings -> General -> Repository name
///      (GitHub auto-redirects old API URLs so existing users keep updating).
///   2. Update [githubRepo] below from `'takht-e-jamshid'` to `'mini-game'`.
///   3. Update `id` in `web/manifest.json` from `"/takht-e-jamshid/"` to
///      `"/mini-game/"`.
///   4. Update `--base-href` in `.github/workflows/ci_and_pages.yml` from
///      `'/takht-e-jamshid/'` to `'/mini-game/'`.
///   5. Do NOT change Android `applicationId` (`com.takhteh.persian_backgammon`)
///      so in-app updates continue installing over existing user installs.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Mini Game';
  static const String appVersion = '1.5.0';
  static const String appVersionFa = '۱.۵.۰';
  static const String creatorNameFa = 'محمد محرمی';
  static const String creatorNameEn = 'Mohammad Moharrami';

  static const String githubOwner = 'mohammadmahrami';
  static const String githubRepo = 'takht-e-jamshid';

  static String get latestReleaseApiUrl =>
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  static String get latestReleaseWebUrl =>
      'https://github.com/$githubOwner/$githubRepo/releases/latest';
}
