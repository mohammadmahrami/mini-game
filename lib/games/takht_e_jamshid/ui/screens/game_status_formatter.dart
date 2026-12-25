import '../../../../core/utils/persian_text.dart';
import '../../engine/engine.dart';

/// Pure formatter producing concise Persian RTL status prompts for [GameScreen].
String formatBackgammonStatusHint({
  required BackgammonGameController game,
  required MatchController match,
  required bool isAiActive,
  required bool vsAi,
  required int? selectedSource,
}) {
  if (game.phase == GamePhase.openingRoll) {
    if (game.pendingHumanOpeningDie != null) {
      return 'تاس شما: ${toPersianDigits(game.pendingHumanOpeningDie!)} — قرعه هوش مصنوعی...';
    }
    final opening = game.lastOpeningRoll;
    if (opening != null && opening.isTie) {
      return 'مساوی (${toPersianDigits(opening.whiteDie)})! دوباره قرعه بیندازید';
    }
    if (vsAi) {
      return 'قرعه شروع: ابتدا شما تاس بیندازید';
    }
    return 'قرعه تک‌تاس برای شروع بازی';
  }
  if (game.phase == GamePhase.gameOver && game.result != null) {
    final res = game.result!;
    final winnerName = match.nameOf(res.winner);
    if (match.isMatchOver) {
      return '$winnerName برنده کل مسابقه شد!';
    }
    return '$winnerName برنده شد — ${winTypeTitle(res.winType)}';
  }
  if (isAiActive) {
    return 'نوبت هوش مصنوعی...';
  }
  if (game.lastBlockedPlayer != null) {
    return '${match.nameOf(game.lastBlockedPlayer!)} حرکت نداشت — نوبت ${match.nameOf(game.currentPlayer)}';
  }
  if (game.canConfirmTurn) {
    if (vsAi) {
      return 'برای نوبت هوش مصنوعی «پایان نوبت» بزنید یا برگشت بزنید';
    }
    return 'نوبت ${match.nameOf(game.currentPlayer)} (تاس یا برگشت)';
  }
  if (game.phase == GamePhase.waitingForRoll) {
    return 'نوبت ${match.nameOf(game.currentPlayer)}: تاس بیندازید';
  }
  if (game.board.barCount(game.currentPlayer) > 0) {
    return 'مهره روی بار را وارد تخته کنید';
  }
  if (selectedSource == null) {
    return 'مهره را انتخاب کنید';
  }
  return 'خانه مقصد را لمس کنید';
}
