import '../../../../core/utils/persian_text.dart';
import '../../engine/engine.dart';

/// Pure formatter producing concise bilingual status prompts for [GameScreen].
/// All numbers remain English digits (0-9).
String formatBackgammonStatusHint({
  required BackgammonGameController game,
  required MatchController match,
  required bool isAiActive,
  required bool vsAi,
  required int? selectedSource,
  bool isEn = false,
}) {
  if (game.phase == GamePhase.openingRoll) {
    if (game.pendingHumanOpeningDie != null) {
      return isEn
          ? 'Your die: ${game.pendingHumanOpeningDie} — AI rolling...'
          : 'تاس شما: ${game.pendingHumanOpeningDie} — قرعه هوش مصنوعی...';
    }
    final opening = game.lastOpeningRoll;
    if (opening != null && opening.isTie) {
      return isEn
          ? 'Tie (${opening.whiteDie})! Roll again'
          : 'مساوی (${opening.whiteDie})! دوباره قرعه بیندازید';
    }
    if (vsAi) {
      return isEn
          ? 'Opening roll: tap to roll first'
          : 'قرعه شروع: ابتدا شما تاس بیندازید';
    }
    return isEn
        ? 'Opening single-die roll to start'
        : 'قرعه تک‌تاس برای شروع بازی';
  }
  if (game.phase == GamePhase.gameOver && game.result != null) {
    final res = game.result!;
    final winnerName = match.nameOf(res.winner);
    if (match.isMatchOver) {
      return isEn
          ? '$winnerName wins the match!'
          : '$winnerName برنده کل مسابقه شد!';
    }
    return isEn
        ? '$winnerName wins — ${winTypeTitle(res.winType, isEn: true)}'
        : '$winnerName برنده شد — ${winTypeTitle(res.winType)}';
  }
  if (isAiActive) {
    return isEn ? 'AI thinking...' : 'نوبت هوش مصنوعی...';
  }
  if (game.lastBlockedPlayer != null) {
    return isEn
        ? '${match.nameOf(game.lastBlockedPlayer!)} blocked — ${match.nameOf(game.currentPlayer)} turn'
        : '${match.nameOf(game.lastBlockedPlayer!)} حرکت نداشت — نوبت ${match.nameOf(game.currentPlayer)}';
  }
  if (game.canConfirmTurn) {
    if (vsAi) {
      return isEn
          ? 'Tap End Turn for AI or Undo'
          : 'برای نوبت هوش مصنوعی «پایان نوبت» بزنید یا برگشت بزنید';
    }
    return isEn
        ? '${match.nameOf(game.currentPlayer)}: roll or undo'
        : 'نوبت ${match.nameOf(game.currentPlayer)} (تاس یا برگشت)';
  }
  if (game.phase == GamePhase.waitingForRoll) {
    return isEn
        ? '${match.nameOf(game.currentPlayer)}: roll dice'
        : 'نوبت ${match.nameOf(game.currentPlayer)}: تاس بیندازید';
  }
  if (game.board.barCount(game.currentPlayer) > 0) {
    return isEn ? 'Enter checker from bar' : 'مهره روی بار را وارد تخته کنید';
  }
  if (selectedSource == null) {
    return isEn ? 'Select a checker' : 'مهره را انتخاب کنید';
  }
  return isEn ? 'Tap destination point' : 'خانه مقصد را لمس کنید';
}
