// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appName => 'Шкільні завдання';

  @override
  String get home => 'Головна';

  @override
  String get settings => 'Налаштування';

  @override
  String get appearance => 'Вигляд';

  @override
  String get theme => 'Тема';

  @override
  String get language => 'Мова';

  @override
  String get system => 'Системна';

  @override
  String get light => 'Світла';

  @override
  String get dark => 'Темна';

  @override
  String get ukrainian => 'Українська';

  @override
  String get english => 'English';

  @override
  String get turkish => 'Türkçe';

  @override
  String get profile => 'Профіль';

  @override
  String get defaultUserName => 'Користувач';

  @override
  String get editName => 'Змінити ім’я';

  @override
  String get cancel => 'Скасувати';

  @override
  String get save => 'Зберегти';

  @override
  String get editAvatar => 'Змінити аватар';

  @override
  String get statistics => 'Статистика';

  @override
  String get usageTime => 'Час використання';

  @override
  String get notAvailable => '—';

  @override
  String get hoursShort => 'год';

  @override
  String get minutesShort => 'хв';

  @override
  String get secondsShort => 'с';

  @override
  String get todayUsageTime => 'Час сьогодні';

  @override
  String get totalUsageTime => 'Загальний час';

  @override
  String get themeGentle => 'Лагідна';

  @override
  String get sectionGeneral => 'Загальні';

  @override
  String get sectionResults => 'Результати';

  @override
  String get sectionData => 'Дані';

  @override
  String get kidsUiTitle => 'Дитячий інтерфейс';

  @override
  String get kidsUiSubtitle => 'Спрощений вигляд для дошкільнят';

  @override
  String get serviceSounds => 'Службові звуки';

  @override
  String get gradeScale => 'Шкала оцінювання';

  @override
  String get gradeScaleHundred => '100-бальна';

  @override
  String get gradeScaleTwelve => '12-бальна';

  @override
  String get gradeScaleVisual => 'Візуальна';

  @override
  String get gradeScaleEmoji => 'Емодзі';

  @override
  String get resultDisplay => 'Відображення результату';

  @override
  String get resultDisplayGrade => 'Лише оцінка';

  @override
  String get resultDisplayDuration => 'Лише тривалість';

  @override
  String get resultDisplayGradeAndDuration => 'Оцінка + тривалість';

  @override
  String get resultAttempt => 'Результат на плитці';

  @override
  String get resultAttemptCurrent => 'Остання спроба';

  @override
  String get resultAttemptBest => 'Найкраща спроба';

  @override
  String get clearResults => 'Скинути результати навчання';

  @override
  String get clearResultsTitle => 'Скинути результати?';

  @override
  String get clearResultsMessage =>
      'Усі результати проходження тем, включно з найкращими, будуть видалені назавжди.';

  @override
  String get clearResultsConfirm => 'Так, скинути';

  @override
  String get no => 'Ні';

  @override
  String get resultsCleared => 'Результати навчання скинуто';

  @override
  String get resetSettings => 'Відновити типові налаштування';

  @override
  String get resetSettingsTitle => 'Відновити налаштування?';

  @override
  String get resetSettingsMessage =>
      'Тема, шкала оцінювання, відображення результату та звуки повернуться до типових значень. Мова й режим інтерфейсу не зміняться.';

  @override
  String get restore => 'Відновити';

  @override
  String treeLoadError(String error) {
    return 'Помилка завантаження дерева: $error';
  }
}
