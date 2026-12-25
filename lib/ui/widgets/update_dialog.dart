import 'package:material_ui/material_ui.dart';

import '../board_theme.dart';
import '../persian_text.dart';
import '../update/update_service.dart';
import 'khatam_painter.dart';

/// Clean Persian modal dialog for downloading and installing a newer Android
/// GitHub Release APK directly via FileProvider.
class UpdateAvailableDialog extends StatefulWidget {
  const UpdateAvailableDialog({
    super.key,
    required this.info,
  });

  final ReleaseUpdateInfo info;

  @override
  State<UpdateAvailableDialog> createState() => _UpdateAvailableDialogState();
}

class _UpdateAvailableDialogState extends State<UpdateAvailableDialog> {
  bool _isDownloading = false;
  double _progress = 0.0;
  String? _statusMessage;
  bool _isError = false;

  Future<void> _startDownloadAndInstall() async {
    if (_isDownloading) return;
    setState(() {
      _isDownloading = true;
      _progress = 0.0;
      _isError = false;
      _statusMessage = 'در حال دانلود نسخه جدید...';
    });

    try {
      final result = await UpdateService.instance.downloadAndInstall(
        widget.info,
        onProgress: (p) {
          if (!mounted) return;
          setState(() => _progress = p);
        },
      );
      if (!mounted) return;
      if (result == 'PERMISSION_REQUIRED') {
        setState(() {
          _isDownloading = false;
          _isError = false;
          _statusMessage =
              'لطفاً مجوز «نصب از منابع ناشناس» را فعال کنید و دوباره «دانلود و نصب» را بزنید.';
        });
      } else {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isError = true;
        _statusMessage =
            'دانلود یا نصب با خطا مواجه شد. اتصال اینترنت را بررسی کرده و دوباره تلاش کنید.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final percentText = toPersianDigits((_progress * 100).round());
    final sizeMb = widget.info.apkSizeBytes > 0
        ? (widget.info.apkSizeBytes / (1024 * 1024)).toStringAsFixed(1)
        : null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 340),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p.woodFrameMid, p.woodFrameDark, p.woodDarkest],
          ),
          border: Border.all(color: p.goldBright, width: 1.6),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.82),
              blurRadius: 22,
            ),
          ],
        ),
        child: CustomPaint(
          foregroundPainter: KhatamFramePainter(
            palette: p,
            borderRadius: 20,
            stripInset: 4,
            stripWidth: 5,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.system_update_rounded,
                      color: p.goldBright,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'نسخه جدید ${widget.info.tagName} منتشر شد!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: p.goldBright,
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
                          color: p.woodDarkest.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: p.goldAccent.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          '$sizeMb MB',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: p.textCream,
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
                      color: p.woodDarkest.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: p.goldDark.withValues(alpha: 0.45),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        widget.info.releaseNotes,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.5,
                          color: p.textCream,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_isDownloading || _statusMessage != null) ...[
                  const SizedBox(height: 10),
                  if (_isDownloading) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _progress > 0 ? _progress : null,
                        minHeight: 7,
                        backgroundColor: p.woodDarkest,
                        color: p.emeraldBright,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'در حال دانلود... $percentText٪',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: p.emeraldBright,
                      ),
                    ),
                  ] else if (_statusMessage != null)
                    Text(
                      _statusMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: _isError ? p.hitHighlight : p.goldBright,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      key: const ValueKey('update_later_button'),
                      onPressed: _isDownloading
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(
                        'بعداً',
                        style: TextStyle(
                          color: p.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      key: const ValueKey('update_install_button'),
                      onPressed:
                          _isDownloading ? null : _startDownloadAndInstall,
                      icon: const Icon(Icons.download_rounded, size: 17),
                      label: const Text('دانلود و نصب'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
