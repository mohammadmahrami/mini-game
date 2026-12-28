import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/theme/app_theme.dart';
import 'chess_board_widget.dart';
import 'chess_style.dart';

/// Opens a live-preview modal bottom sheet for choosing Chess piece style,
/// piece color set, and board theme.
Future<ChessVisualSettings?> showChessStyleSheet(
  BuildContext context, {
  required ChessVisualSettings initial,
  required ValueChanged<ChessVisualSettings> onChanged,
}) {
  return showModalBottomSheet<ChessVisualSettings>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ChessStyleSheetContent(
      initial: initial,
      onChanged: onChanged,
    ),
  );
}

class _ChessStyleSheetContent extends StatefulWidget {
  const _ChessStyleSheetContent({
    required this.initial,
    required this.onChanged,
  });

  final ChessVisualSettings initial;
  final ValueChanged<ChessVisualSettings> onChanged;

  @override
  State<_ChessStyleSheetContent> createState() =>
      _ChessStyleSheetContentState();
}

class _ChessStyleSheetContentState extends State<_ChessStyleSheetContent> {
  late ChessVisualSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initial;
  }

  void _update(ChessVisualSettings next) {
    setState(() => _settings = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: c.borderStrong, width: 1.2),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.palette_rounded, color: c.accentStrong, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      en ? 'Board & Piece Style' : 'استایل مهره و صفحه',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('chess_style_done_button'),
                    onPressed: () => Navigator.of(context).pop(_settings),
                    child: Text(en ? 'Done' : 'تایید'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ChessStylePreviewStrip(settings: _settings),
              const SizedBox(height: 16),
              Text(
                en ? 'Piece Style' : 'مدل مهره‌ها',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final style in ChessPieceStyle.values)
                    ChoiceChip(
                      key: ValueKey('chess_piece_style_${style.storageKey}'),
                      label: Text(en ? style.labelEn : style.labelFa),
                      selected: _settings.pieceStyle == style,
                      onSelected: (_) =>
                          _update(_settings.copyWith(pieceStyle: style)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                en ? 'Piece Colors' : 'رنگ مهره‌ها',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final palette in ChessPieceColorSet.values)
                    _SwatchChip(
                      key: ValueKey('chess_piece_color_${palette.storageKey}'),
                      label: en ? palette.labelEn : palette.labelFa,
                      swatchA: palette.whiteTop,
                      swatchB: palette.blackBottom,
                      selected: _settings.pieceColorSet == palette,
                      colors: c,
                      onTap: () => _update(
                        _settings.copyWith(pieceColorSet: palette),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                en ? 'Board Theme' : 'طرح صفحه شطرنج',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final theme in ChessBoardTheme.values)
                    _SwatchChip(
                      key: ValueKey('chess_board_theme_${theme.storageKey}'),
                      label: en ? theme.labelEn : theme.labelFa,
                      swatchA: theme.lightSquare,
                      swatchB: theme.darkSquare,
                      selected: _settings.boardTheme == theme,
                      colors: c,
                      onTap: () =>
                          _update(_settings.copyWith(boardTheme: theme)),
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

class _SwatchChip extends StatelessWidget {
  const _SwatchChip({
    super.key,
    required this.label,
    required this.swatchA,
    required this.swatchB,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final Color swatchA;
  final Color swatchB;
  final bool selected;
  final AppResolvedColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? colors.accent.withValues(alpha: colors.isDark ? 0.24 : 0.16)
              : colors.bgBottom.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? colors.accentStrong : colors.border,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: Colors.black.withValues(alpha: 0.25),
                  width: 0.8,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3.2),
                child: Row(
                  children: [
                    Expanded(child: ColoredBox(color: swatchA)),
                    Expanded(child: ColoredBox(color: swatchB)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
