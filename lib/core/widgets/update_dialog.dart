import 'package:material_ui/material_ui.dart';

import '../l10n/app_l10n.dart';
import '../theme/app_theme.dart';
import '../update/update_service.dart';

/// Clean Persian modal dialog for downloading, SHA-256 verifying, and
/// installing a newer Android GitHub Release APK directly via FileProvider.
///
/// Uses [WidgetsBindingObserver] so when the user returns from Android's
/// `REQUEST_INSTALL_PACKAGES` settings screen (`AppLifecycleState.resumed`),
/// installation resumes automatically without re-downloading.
class UpdateAvailableDialog extends StatefulWidget {
  const UpdateAvailableDialog({
    super.key,
    required this.info,
  });

  final ReleaseUpdateInfo info;

  @override
  State<UpdateAvailableDialog> createState() => _UpdateAvailableDialogState();
}

class _UpdateAvailableDialogState extends State<UpdateAvailableDialog>
    with WidgetsBindingObserver {
  bool _isDownloading = false;
  bool _awaitingInstallPermission = false;
  String? _pendingVerifiedApkPath;
  DownloadProgress? _downloadProgress;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _awaitingInstallPermission &&
        _pendingVerifiedApkPath != null &&
        !_isDownloading) {
      _resumeInstallFromCache();
    }
  }

  Future<void> _resumeInstallFromCache() async {
    final apkPath = _pendingVerifiedApkPath;
    if (apkPath == null) return;
    try {
      final result = await UpdateService.instance.resumeCachedInstall(apkPath);
      if (!mounted) return;
      if (result.needsPermission) {
        setState(() {
          _awaitingInstallPermission = true;
          _isError = false;
          _statusMessage = AppL10n.t(
            context,
            'مجوز «نصب از منابع ناشناس» هنوز فعال نشده است. پس از فعال‌سازی روی «ادامه نصب» بزنید.',
            'Install permission is not enabled yet. Enable it and tap Resume Install.',
          );
        });
      } else {
        _awaitingInstallPermission = false;
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _awaitingInstallPermission = false;
        _isError = true;
        _statusMessage = AppL10n.t(
          context,
          'اجرای نصب با خطا مواجه شد. لطفاً دوباره تلاش کنید.',
          'Failed to launch installer. Please try again.',
        );
      });
    }
  }

  Future<void> _startDownloadAndInstall() async {
    if (_isDownloading) return;
    if (_pendingVerifiedApkPath != null && _awaitingInstallPermission) {
      await _resumeInstallFromCache();
      return;
    }

    setState(() {
      _isDownloading = true;
      _awaitingInstallPermission = false;
      _downloadProgress = null;
      _isError = false;
      _statusMessage = 'در حال آماده‌سازی دانلود...';
    });

    try {
      final result = await UpdateService.instance.downloadAndInstall(
        widget.info,
        onProgress: (p) {
          if (!mounted) return;
          setState(() => _downloadProgress = p);
        },
        onPhaseChanged: (phaseMsg) {
          if (!mounted) return;
          setState(() => _statusMessage = phaseMsg);
        },
      );
      if (!mounted) return;
      if (result.needsPermission) {
        setState(() {
          _isDownloading = false;
          _awaitingInstallPermission = true;
          _pendingVerifiedApkPath = result.filePath;
          _isError = false;
          _statusMessage =
              'اصالت فایل تأیید شد. مجوز نصب را فعال کرده و به برنامه برگردید تا نصب خودکار ادامه یابد.';
        });
      } else {
        Navigator.of(context).pop();
      }
    } on ChecksumMismatchException catch (e) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _awaitingInstallPermission = false;
        _pendingVerifiedApkPath = null;
        _isError = true;
        _statusMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _awaitingInstallPermission = false;
        _isError = true;
        _statusMessage =
            'دانلود یا نصب با خطا مواجه شد. اتصال اینترنت را بررسی کرده و دوباره تلاش کنید.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final dp = _downloadProgress;
    final progressValue = dp?.fraction ?? 0.0;
    final percentText = (progressValue * 100).round().toString();
    final sizeMb = widget.info.apkSizeBytes > 0
        ? (widget.info.apkSizeBytes / (1024 * 1024)).toStringAsFixed(1)
        : null;
    final canResumeInstall =
        _awaitingInstallPermission && _pendingVerifiedApkPath != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 420),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: c.surface,
          border: Border.all(color: c.borderStrong, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.56 : 0.16),
              blurRadius: 10,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.system_update_rounded,
                    color: c.accentStrong,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      en
                          ? 'New version ${widget.info.tagName} is available!'
                          : 'نسخه جدید ${widget.info.tagName} منتشر شد!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: c.accentStrong,
                      ),
                    ),
                  ),
                  if (sizeMb != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceElevated,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: c.border),
                      ),
                      child: Text(
                        '$sizeMb MB',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: c.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.surfaceMuted,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: c.border),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      widget.info.releaseNotes,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // One-time migration note for pre-permanent-signing versions (v1.3 / v1.4)
              Container(
                key: const ValueKey('update_signature_note'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: c.accent.withValues(alpha: c.isDark ? 0.14 : 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: c.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: c.accentStrong,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        en
                            ? 'If installing over older pre-signing versions (v1.3 / v1.4) shows a signature mismatch, uninstall once and install this version.'
                            : 'اگر نصب روی نسخه‌های قدیمی‌تر قبل از امضای دائمی (v1.3 یا v1.4) خطای عدم تطابق امضا داد، یک‌بار نسخه قبلی را پاک کرده و این نسخه را نصب کنید.',
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.45,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isDownloading || _statusMessage != null) ...[
                const SizedBox(height: 10),
                if (_isDownloading) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progressValue > 0 ? progressValue : null,
                      minHeight: 7,
                      backgroundColor: c.surfaceElevated,
                      color: c.success,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    progressValue > 0
                        ? '${_statusMessage ?? (en ? 'Downloading...' : 'در حال دانلود...')} ($percentText%)'
                        : (_statusMessage ?? (en ? 'Preparing...' : 'در حال آماده‌سازی...')),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: c.success,
                    ),
                  ),
                  if (dp != null && dp.receivedBytes > 0) ...[
                    const SizedBox(height: 2),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        dp.speedLabel.isNotEmpty
                            ? '${dp.sizeLabel}  •  ${dp.speedLabel}'
                            : dp.sizeLabel,
                        key: const ValueKey('update_download_metrics'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: c.textMuted,
                        ),
                      ),
                    ),
                  ],
                ] else if (_statusMessage != null)
                  Text(
                    _statusMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _isError ? c.danger : c.accentStrong,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  TextButton(
                    key: const ValueKey('update_later_button'),
                    onPressed: _isDownloading
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(
                      en ? 'Later' : 'بعداً',
                      style: TextStyle(
                        color: c.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    key: ValueKey(
                      canResumeInstall
                          ? 'update_resume_install_button'
                          : 'update_install_button',
                    ),
                    onPressed: _isDownloading ? null : _startDownloadAndInstall,
                    icon: Icon(
                      canResumeInstall
                          ? Icons.install_mobile_rounded
                          : Icons.download_rounded,
                      size: 17,
                    ),
                    label: Text(
                      canResumeInstall
                          ? (en ? 'Resume Install' : 'ادامه نصب')
                          : (en ? 'Download & Install' : 'دانلود و نصب'),
                    ),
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
