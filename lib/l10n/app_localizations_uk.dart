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

  @override
  String get close => 'Закрити';

  @override
  String get stay => 'Залишитися';

  @override
  String get exitAction => 'Вийти';

  @override
  String get finish => 'Завершити';

  @override
  String get next => 'Далі';

  @override
  String get continueAction => 'Продовжити';

  @override
  String get start => 'Почати';

  @override
  String get results => 'Результати';

  @override
  String get result => 'Результат';

  @override
  String get help => 'Довідка';

  @override
  String get reset => 'Скинути';

  @override
  String get yes => 'Так';

  @override
  String get play => 'Відтворити';

  @override
  String get stop => 'Зупинити';

  @override
  String errorMessage(Object error) {
    return 'Помилка: $error';
  }

  @override
  String parentGateQuestion(Object a, Object b) {
    return 'Результат множення:\n$a на $b';
  }

  @override
  String get numberSix => 'шість';

  @override
  String get numberSeven => 'сім';

  @override
  String get numberEight => 'вісім';

  @override
  String get numberNine => 'дев\'ять';

  @override
  String get finishAndSaveTitle => 'Завершити й зберегти?';

  @override
  String get exitTitle => 'Вийти з проходження?';

  @override
  String get resultWillBeLost =>
      'Поточний результат проходження буде втрачено.';

  @override
  String get topicNotPlayed => 'Ця тема ще не проходилася.';

  @override
  String get scoringRulesBelow => 'Нижче наведено правила оцінювання.';

  @override
  String get noBestAttempt =>
      'Зарахованих спроб, які встановили найкращий результат, ще немає.';

  @override
  String get resetResultTitle => 'Скинути результат?';

  @override
  String get resetResultMessage =>
      'Поточний і найкращий результат цієї теми буде видалено назавжди.';

  @override
  String dateLine(Object value) {
    return 'Дата: $value';
  }

  @override
  String scoreLine(Object value) {
    return 'Результат: $value';
  }

  @override
  String passedLine(Object value) {
    return 'Зараховано: $value';
  }

  @override
  String tasksLine(Object done, Object total) {
    return 'Виконано завдань: $done із $total';
  }

  @override
  String accuracyLine(Object correct, Object percent, Object total) {
    return 'Точність: $correct із $total ($percent)';
  }

  @override
  String durationLine(Object value) {
    return 'Тривалість: $value';
  }

  @override
  String streakLine(Object value) {
    return 'Серія: $value';
  }

  @override
  String pairsLine(Object value) {
    return 'Пар складено: $value';
  }

  @override
  String get howGraded => 'Як формується оцінка';

  @override
  String get gradingSettings => 'Налаштування оцінювання';

  @override
  String get passingConditions => 'Умови зарахування';

  @override
  String get lastAttemptResults => 'Результати останньої спроби';

  @override
  String minAccuracyLine(Object value) {
    return 'Мінімальна точність: $value';
  }

  @override
  String maxTimeLine(Object value) {
    return 'Максимальний час: $value';
  }

  @override
  String maxFailuresLine(Object value) {
    return 'Максимальна кількість помилок: $value';
  }

  @override
  String maxFailuresActualLine(Object actual, Object max) {
    return 'Максимальна кількість помилок: $max (фактично: $actual)';
  }

  @override
  String accuracyWeightLine(Object value) {
    return 'Точність: вага $value';
  }

  @override
  String timeWeightLine(Object value) {
    return 'Час: вага $value';
  }

  @override
  String targetTimeLine(Object value) {
    return 'Цільовий час: $value';
  }

  @override
  String timeLimitLine(Object value) {
    return 'Граничний час критерію: $value';
  }

  @override
  String get noCriteria => 'Не налаштовано критерії з додатною вагою.';

  @override
  String completionReasonLine(Object value) {
    return 'Причина завершення: $value';
  }

  @override
  String get noEvaluationDetails =>
      'Детальний розрахунок оцінки для цієї спроби недоступний.';

  @override
  String get criteriaCalculation => 'Розрахунок за критеріями';

  @override
  String get criterionAccuracy => 'Точність';

  @override
  String get criterionTime => 'Час';

  @override
  String actualAccuracyLine(Object value) {
    return 'Фактична точність: $value';
  }

  @override
  String actualTimeLine(Object value) {
    return 'Фактичний час: $value';
  }

  @override
  String criterionScoreLine(Object value) {
    return 'Оцінка критерію: $value';
  }

  @override
  String criterionWeightLine(Object value) {
    return 'Вага у фінальній оцінці: $value';
  }

  @override
  String contributionLine(Object value) {
    return 'Внесок у фінальну оцінку: $value';
  }

  @override
  String criteriaScoreLine(Object value) {
    return 'Оцінка за критеріями: $value';
  }

  @override
  String get attemptNotPassed =>
      'Підсумковий результат спроби: 0, тему не зараховано.';

  @override
  String get passingCheck => 'Перевірка умов зарахування';

  @override
  String get noExtraConditions => 'Додаткових умов зарахування не налаштовано.';

  @override
  String get conditionMet => 'виконано';

  @override
  String get conditionNotMet => 'не виконано';

  @override
  String get reasonCompleted => 'Усі завдання завершено';

  @override
  String get reasonFailureLimit => 'Досягнуто ліміту помилок';

  @override
  String get reasonEdge => 'Досягнуто краю ігрової області';

  @override
  String get reasonQuit => 'Гру завершено гравцем';

  @override
  String get retryLabel => 'Ще раз';

  @override
  String get timeExpiredTitle => 'Час вичерпано';

  @override
  String get timeExpiredMessage => 'Час на проходження теми завершено.';

  @override
  String get goalReached => 'Мету досягнуто!';

  @override
  String get newRecord => 'Новий рекорд!';

  @override
  String get gameOver => 'Гру завершено';

  @override
  String gameStreakLine(Object value) {
    return 'Серія в цій грі: $value';
  }

  @override
  String gameStreakOfGoalLine(Object goal, Object value) {
    return 'Серія в цій грі: $value із $goal';
  }

  @override
  String goalLine(Object value) {
    return 'Мета: $value';
  }

  @override
  String recordLine(Object value) {
    return 'Рекорд: $value';
  }

  @override
  String get exitSavedStreakContinues =>
      'Результат збережеться, серія продовжиться наступного разу.';

  @override
  String get exitStreakSaved => 'Серія збережеться.';

  @override
  String get exitSavedWithoutStreak =>
      'Результат збережеться, але поточна серія ні.';

  @override
  String get exitSaved => 'Результат буде збережено.';

  @override
  String get confirm => 'Підтвердити';

  @override
  String get loading => 'Завантажуємо...';

  @override
  String get unlimitedMistakes => 'Кількість помилок не обмежена';

  @override
  String mistakesLeft(Object count) {
    return 'Помилок до завершення теми: $count';
  }

  @override
  String streakTooltip(Object best, Object current) {
    return 'Поточна серія: $current, найкраща: $best';
  }

  @override
  String get promptBuildWord => 'Склади слово';

  @override
  String get promptTypeWord => 'Набери слово';

  @override
  String get promptHowMuch => 'Скільки буде?';

  @override
  String get promptCountItems => 'Скільки предметів на малюнку?';

  @override
  String get promptFind => 'Знайди';

  @override
  String get promptFindAll => 'Знайди всі';

  @override
  String get promptFindAny => 'Знайди будь-який';

  @override
  String get promptListen => 'Послухай і знайди правильну відповідь';

  @override
  String get promptImageToWord => 'Яке слово відповідає зображенню?';

  @override
  String get promptWordToImage => 'Яке зображення відповідає слову?';

  @override
  String get promptWordToWord => 'Знайди відповідне слово';

  @override
  String get promptFindAnswer => 'Знайди правильну відповідь';

  @override
  String promptFirstPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'Яка літера перша?',
      'other': 'Який склад перший?',
    });
    return '$_temp0';
  }

  @override
  String promptLastPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'Яка літера остання?',
      'other': 'Який склад останній?',
    });
    return '$_temp0';
  }

  @override
  String promptOnePart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'літеру',
      'other': 'склад',
    });
    return 'Вибери $_temp0 із цього слова';
  }

  @override
  String promptAllParts(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'літери',
      'other': 'склади',
    });
    return 'Вибери всі $_temp0 цього слова';
  }

  @override
  String promptSomeParts(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'літери',
      'other': 'склади',
    });
    return 'Вибери всі $_temp0 з цього слова.';
  }

  @override
  String promptOneWithPart(String part, String target, String place) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'image': 'зображення',
      'other': 'слово',
    });
    String _temp1 = intl.Intl.selectLogic(part, {
      'letter': 'цією літерою',
      'other': 'цим складом',
    });
    String _temp2 = intl.Intl.selectLogic(place, {
      'first': ' на початку',
      'last': ' в кінці',
      'middle': ' всередині слова',
      'other': '',
    });
    return 'Знайди $_temp0 з $_temp1$_temp2';
  }

  @override
  String promptAllWithPart(String part, String target, String place) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'image': 'зображення',
      'other': 'слова',
    });
    String _temp1 = intl.Intl.selectLogic(part, {
      'letter': 'цією літерою',
      'other': 'цим складом',
    });
    String _temp2 = intl.Intl.selectLogic(place, {
      'first': ' на початку',
      'last': ' в кінці',
      'middle': ' всередині слова',
      'other': '',
    });
    return 'Знайди всі $_temp0 з $_temp1$_temp2.';
  }

  @override
  String get promptMayBeNone => 'Їх може не бути.';

  @override
  String get fallingHintUseShift => 'Натисни разом із Shift';

  @override
  String get fallingHintReleaseShift => 'Відпусти Shift і перевір Caps Lock';

  @override
  String fallingHintSwitchLayout(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'uk': 'українську',
      'en': 'англійську',
      'tr': 'турецьку',
      'other': '$language',
    });
    return 'Перемкни розкладку клавіатури на $_temp0';
  }
}
