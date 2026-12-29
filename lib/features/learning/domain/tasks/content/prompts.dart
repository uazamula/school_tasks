import '../../../../../l10n/app_localizations.dart';

/// Тексти без параметрів. Статичні методи можна вживати в const.
abstract final class Prompts {
  static String buildWord(AppLocalizations l) => l.promptBuildWord;
  static String typeWord(AppLocalizations l) => l.promptTypeWord;
  static String howMuch(AppLocalizations l) => l.promptHowMuch;
  static String countItems(AppLocalizations l) => l.promptCountItems;
  static String find(AppLocalizations l) => l.promptFind;
  static String findAll(AppLocalizations l) => l.promptFindAll;
  static String findAny(AppLocalizations l) => l.promptFindAny;
  static String listen(AppLocalizations l) => l.promptListen;
  static String imageToWord(AppLocalizations l) => l.promptImageToWord;
  static String wordToImage(AppLocalizations l) => l.promptWordToImage;
  static String wordToWord(AppLocalizations l) => l.promptWordToWord;
  static String findAnswer(AppLocalizations l) => l.promptFindAnswer;
}
