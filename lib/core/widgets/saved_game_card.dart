import 'package:material_ui/material_ui.dart';

import '../l10n/app_l10n.dart';
import '../theme/app_theme.dart';

/// Shows a lightweight bilingual confirmation dialog before deleting a saved game.
/// Returns `true` only if the user explicitly confirms deletion.
Future<bool> confirmDeleteSavedGame(
  BuildContext context, {
  Key confirmButtonKey = const ValueKey('confirm_delete_saved_button'),
}) async {
  final c = AppThemeScope.colorsOf(context);
  final en = AppL10n.isEn(context);

  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.borderStrong),
      ),
      title: Row(
        children: [
          Icon(Icons.delete_outline_rounded, color: c.danger, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              en ? 'Delete Saved Game?' : 'حذف بازی ذخیره‌شده؟',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        en
            ? 'Your unfinished progress for this game will be permanently deleted.'
            : 'پیشرفت بازی نیمه‌تمام این مود برای همیشه پاک می‌شود. مطمئن هستید؟',
        style: TextStyle(fontSize: 13, height: 1.45, color: c.textMuted),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(en ? 'Cancel' : 'انصراف'),
        ),
        ElevatedButton(
          key: confirmButtonKey,
          onPressed: () => Navigator.of(ctx).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: c.danger,
            foregroundColor: Colors.white,
          ),
          child: Text(en ? 'Delete' : 'حذف'),
        ),
      ],
    ),
  );
  return result == true;
}

/// Reusable compact saved-game banner displaying Resume + Delete Saved Game
/// with confirmation across all game lobbies.
class SavedGameResumeCard extends StatelessWidget {
  const SavedGameResumeCard({
    super.key,
    required this.title,
    required this.resumeLabel,
    required this.resumeKey,
    required this.deleteKey,
    required this.onResume,
    required this.onDeleteConfirmed,
    this.badgeText,
  });

  final String title;
  final String resumeLabel;
  final Key resumeKey;
  final Key deleteKey;
  final VoidCallback onResume;
  final Future<void> Function() onDeleteConfirmed;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.accentStrong, width: 1.35),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.play_circle_filled_rounded,
                color: c.accentStrong,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: c.textPrimary,
                  ),
                ),
              ),
              if (badgeText != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    badgeText!,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: c.accentStrong,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              TextButton.icon(
                key: deleteKey,
                onPressed: () async {
                  final ok = await confirmDeleteSavedGame(context);
                  if (ok && context.mounted) {
                    await onDeleteConfirmed();
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: c.danger,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: Text(
                  en ? 'Delete' : 'حذف',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            key: resumeKey,
            onPressed: onResume,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(resumeLabel),
          ),
        ],
      ),
    );
  }
}
