import 'package:material_ui/material_ui.dart';

import '../l10n/app_l10n.dart';
import '../theme/app_theme.dart';
import '../theme/board_theme.dart';
import '../update/update_service.dart';
import 'update_dialog.dart';

/// Shared manual "بررسی به‌روزرسانی" row for Android.
/// Hidden automatically on Web/PWA where Service Worker handles updates.
class UpdateCheckRow extends StatefulWidget {
  const UpdateCheckRow({
    super.key,
    required this.palette,
    this.appColors,
    this.hostContext,
    this.closeSheetOnUpdate = false,
  });

  final BoardPalette palette;
  final AppResolvedColors? appColors;

  /// Optional parent context for presenting [UpdateAvailableDialog] after
  /// closing a bottom sheet.
  final BuildContext? hostContext;
  final bool closeSheetOnUpdate;

  @override
  State<UpdateCheckRow> createState() => _UpdateCheckRowState();
}

class _UpdateCheckRowState extends State<UpdateCheckRow> {
  bool _isChecking = false;
  String? _feedback;

  Future<void> _handleCheck() async {
    if (_isChecking) return;
    setState(() {
      _isChecking = true;
      _feedback = null;
    });
    final res = await UpdateService.instance.checkForUpdate(manual: true);
    if (!mounted) return;
    setState(() {
      _isChecking = false;
      if (res.status == UpdateCheckStatus.upToDate) {
        _feedback = AppL10n.t(
          context,
          'برنامه به آخرین نسخه به‌روز است.',
          'You are on the latest version.',
        );
      } else if (res.status == UpdateCheckStatus.networkError) {
        _feedback = AppL10n.t(
          context,
          'اتصال اینترنت برقرار نشد.',
          'Could not reach server.',
        );
      }
    });
    if (res.status == UpdateCheckStatus.updateAvailable && res.update != null) {
      final targetCtx = widget.hostContext ?? context;
      if (widget.closeSheetOnUpdate && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      if (targetCtx.mounted) {
        showDialog<void>(
          context: targetCtx,
          builder: (_) => UpdateAvailableDialog(info: res.update!),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!UpdateService.instance.isSupported) {
      return const SizedBox.shrink();
    }
    final p = widget.palette;
    final c = widget.appColors;
    final fgColor = c?.accentStrong ?? p.goldBright;
    final borderColor = c?.borderStrong ?? p.goldAccent.withValues(alpha: 0.65);
    final feedbackColor = c?.textMuted ?? p.textMuted;

    return Row(
      children: [
        OutlinedButton.icon(
          key: const ValueKey('check_update_button'),
          onPressed: _isChecking ? null : _handleCheck,
          style: OutlinedButton.styleFrom(
            foregroundColor: fgColor,
            side: BorderSide(color: borderColor),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.system_update_rounded, size: 16),
          label: Text(
            _isChecking
                ? AppL10n.t(context, 'در حال بررسی...', 'Checking...')
                : AppL10n.t(context, 'بررسی به‌روزرسانی', 'Check for Updates'),
            style: const TextStyle(fontSize: 11.5),
          ),
        ),
        if (_feedback != null) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _feedback!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: feedbackColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
