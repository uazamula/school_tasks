// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'School Tasks';

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get ukrainian => 'Українська';

  @override
  String get english => 'English';

  @override
  String get turkish => 'Türkçe';

  @override
  String get profile => 'Profile';

  @override
  String get defaultUserName => 'User';

  @override
  String get editName => 'Edit name';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get editAvatar => 'Change avatar';

  @override
  String get statistics => 'Statistics';

  @override
  String get usageTime => 'Usage time';

  @override
  String get notAvailable => '—';

  @override
  String get hoursShort => 'h';

  @override
  String get minutesShort => 'm';

  @override
  String get secondsShort => 's';

  @override
  String get todayUsageTime => 'Today';

  @override
  String get totalUsageTime => 'Total';

  @override
  String get themeGentle => 'Gentle';

  @override
  String get sectionGeneral => 'General';

  @override
  String get sectionResults => 'Results';

  @override
  String get sectionData => 'Data';

  @override
  String get kidsUiTitle => 'Kids interface';

  @override
  String get kidsUiSubtitle => 'Simplified view for preschoolers';

  @override
  String get serviceSounds => 'Interface sounds';

  @override
  String get gradeScale => 'Grading scale';

  @override
  String get gradeScaleHundred => '100-point';

  @override
  String get gradeScaleTwelve => '12-point';

  @override
  String get gradeScaleVisual => 'Visual';

  @override
  String get gradeScaleEmoji => 'Emoji';

  @override
  String get resultDisplay => 'Result display';

  @override
  String get resultDisplayGrade => 'Grade only';

  @override
  String get resultDisplayDuration => 'Time only';

  @override
  String get resultDisplayGradeAndDuration => 'Grade + time';

  @override
  String get resultAttempt => 'Result on the tile';

  @override
  String get resultAttemptCurrent => 'Latest attempt';

  @override
  String get resultAttemptBest => 'Best attempt';

  @override
  String get clearResults => 'Clear learning results';

  @override
  String get clearResultsTitle => 'Clear results?';

  @override
  String get clearResultsMessage =>
      'All topic results, including the best ones, will be permanently deleted.';

  @override
  String get clearResultsConfirm => 'Yes, clear';

  @override
  String get no => 'No';

  @override
  String get resultsCleared => 'Learning results cleared';

  @override
  String get resetSettings => 'Restore default settings';

  @override
  String get resetSettingsTitle => 'Restore settings?';

  @override
  String get resetSettingsMessage =>
      'Theme, grading scale, result display and sounds will return to their defaults. Language and interface mode will not change.';

  @override
  String get restore => 'Restore';

  @override
  String treeLoadError(String error) {
    return 'Failed to load the topic tree: $error';
  }

  @override
  String get close => 'Close';

  @override
  String get stay => 'Stay';

  @override
  String get exitAction => 'Exit';

  @override
  String get finish => 'Finish';

  @override
  String get next => 'Next';

  @override
  String get continueAction => 'Continue';

  @override
  String get start => 'Start';

  @override
  String get results => 'Results';

  @override
  String get result => 'Result';

  @override
  String get help => 'Help';

  @override
  String get reset => 'Reset';

  @override
  String get yes => 'Yes';

  @override
  String get play => 'Play';

  @override
  String get stop => 'Stop';

  @override
  String errorMessage(Object error) {
    return 'Error: $error';
  }

  @override
  String parentGateQuestion(Object a, Object b) {
    return 'Multiply:\n$a by $b';
  }

  @override
  String get numberSix => 'six';

  @override
  String get numberSeven => 'seven';

  @override
  String get numberEight => 'eight';

  @override
  String get numberNine => 'nine';

  @override
  String get finishAndSaveTitle => 'Finish and save?';

  @override
  String get exitTitle => 'Leave the topic?';

  @override
  String get resultWillBeLost => 'Your current progress will be lost.';

  @override
  String get topicNotPlayed => 'You haven\'t played this topic yet.';

  @override
  String get scoringRulesBelow => 'The grading rules are below.';

  @override
  String get noBestAttempt => 'There is no passed best attempt yet.';

  @override
  String get resetResultTitle => 'Reset the result?';

  @override
  String get resetResultMessage =>
      'The latest and best results for this topic will be permanently deleted.';

  @override
  String dateLine(Object value) {
    return 'Date: $value';
  }

  @override
  String scoreLine(Object value) {
    return 'Score: $value';
  }

  @override
  String passedLine(Object value) {
    return 'Passed: $value';
  }

  @override
  String tasksLine(Object done, Object total) {
    return 'Tasks completed: $done of $total';
  }

  @override
  String accuracyLine(Object correct, Object percent, Object total) {
    return 'Accuracy: $correct of $total ($percent)';
  }

  @override
  String durationLine(Object value) {
    return 'Time: $value';
  }

  @override
  String streakLine(Object value) {
    return 'Streak: $value';
  }

  @override
  String pairsLine(Object value) {
    return 'Pairs matched: $value';
  }

  @override
  String get howGraded => 'How the grade is calculated';

  @override
  String get gradingSettings => 'Grading settings';

  @override
  String get passingConditions => 'Passing conditions';

  @override
  String get lastAttemptResults => 'Latest attempt details';

  @override
  String minAccuracyLine(Object value) {
    return 'Minimum accuracy: $value';
  }

  @override
  String maxTimeLine(Object value) {
    return 'Maximum time: $value';
  }

  @override
  String maxFailuresLine(Object value) {
    return 'Maximum mistakes: $value';
  }

  @override
  String maxFailuresActualLine(Object actual, Object max) {
    return 'Maximum mistakes: $max (actual: $actual)';
  }

  @override
  String accuracyWeightLine(Object value) {
    return 'Accuracy: weight $value';
  }

  @override
  String timeWeightLine(Object value) {
    return 'Time: weight $value';
  }

  @override
  String targetTimeLine(Object value) {
    return 'Target time: $value';
  }

  @override
  String timeLimitLine(Object value) {
    return 'Criterion time limit: $value';
  }

  @override
  String get noCriteria => 'No criteria with a positive weight.';

  @override
  String completionReasonLine(Object value) {
    return 'Finished because: $value';
  }

  @override
  String get noEvaluationDetails => 'No detailed calculation for this attempt.';

  @override
  String get criteriaCalculation => 'Calculation by criteria';

  @override
  String get criterionAccuracy => 'Accuracy';

  @override
  String get criterionTime => 'Time';

  @override
  String actualAccuracyLine(Object value) {
    return 'Actual accuracy: $value';
  }

  @override
  String actualTimeLine(Object value) {
    return 'Actual time: $value';
  }

  @override
  String criterionScoreLine(Object value) {
    return 'Criterion score: $value';
  }

  @override
  String criterionWeightLine(Object value) {
    return 'Weight in final grade: $value';
  }

  @override
  String contributionLine(Object value) {
    return 'Contribution to final grade: $value';
  }

  @override
  String criteriaScoreLine(Object value) {
    return 'Score by criteria: $value';
  }

  @override
  String get attemptNotPassed => 'Final attempt result: 0, topic not passed.';

  @override
  String get passingCheck => 'Passing conditions check';

  @override
  String get noExtraConditions => 'No additional passing conditions.';

  @override
  String get conditionMet => 'met';

  @override
  String get conditionNotMet => 'not met';

  @override
  String get reasonCompleted => 'All tasks completed';

  @override
  String get reasonFailureLimit => 'Mistake limit reached';

  @override
  String get reasonEdge => 'Reached the edge of the play area';

  @override
  String get reasonQuit => 'Ended by the player';

  @override
  String get retryLabel => 'Again';

  @override
  String get timeExpiredTitle => 'Time is up';

  @override
  String get timeExpiredMessage => 'The time for this topic has ended.';

  @override
  String get goalReached => 'Goal reached!';

  @override
  String get newRecord => 'New record!';

  @override
  String get gameOver => 'Game over';

  @override
  String gameStreakLine(Object value) {
    return 'Streak this game: $value';
  }

  @override
  String gameStreakOfGoalLine(Object goal, Object value) {
    return 'Streak this game: $value of $goal';
  }

  @override
  String goalLine(Object value) {
    return 'Goal: $value';
  }

  @override
  String recordLine(Object value) {
    return 'Record: $value';
  }

  @override
  String get exitSavedStreakContinues =>
      'The result will be saved and the streak will continue next time.';

  @override
  String get exitStreakSaved => 'The streak will be saved.';

  @override
  String get exitSavedWithoutStreak =>
      'The result will be saved, but the current streak will not.';

  @override
  String get exitSaved => 'The result will be saved.';

  @override
  String get confirm => 'Confirm';

  @override
  String get loading => 'Loading...';

  @override
  String get unlimitedMistakes => 'Unlimited mistakes';

  @override
  String mistakesLeft(Object count) {
    return 'Mistakes left: $count';
  }

  @override
  String streakTooltip(Object best, Object current) {
    return 'Current streak: $current, best: $best';
  }

  @override
  String get promptBuildWord => 'Build the word';

  @override
  String get promptTypeWord => 'Type the word';

  @override
  String get promptHowMuch => 'How much is it?';

  @override
  String get promptCountItems => 'How many items are in the picture?';

  @override
  String get promptFind => 'Find';

  @override
  String get promptFindAll => 'Find all';

  @override
  String get promptFindAny => 'Find any';

  @override
  String get promptListen => 'Listen and find the right answer';

  @override
  String get promptImageToWord => 'Which word matches the picture?';

  @override
  String get promptWordToImage => 'Which picture matches the word?';

  @override
  String get promptWordToWord => 'Find the matching word';

  @override
  String get promptFindAnswer => 'Find the right answer';

  @override
  String promptFirstPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'Which letter is first?',
      'other': 'Which syllable is first?',
    });
    return '$_temp0';
  }

  @override
  String promptLastPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'Which letter is last?',
      'other': 'Which syllable is last?',
    });
    return '$_temp0';
  }

  @override
  String promptOnePart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'letter',
      'other': 'syllable',
    });
    return 'Choose a $_temp0 from this word';
  }

  @override
  String promptAllParts(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'letters',
      'other': 'syllables',
    });
    return 'Choose all the $_temp0 of this word';
  }

  @override
  String promptSomeParts(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'letters',
      'other': 'syllables',
    });
    return 'Choose all the $_temp0 from this word.';
  }

  @override
  String promptOneWithPart(String part, String target, String place) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'image': 'picture',
      'other': 'word',
    });
    String _temp1 = intl.Intl.selectLogic(part, {
      'letter': 'letter',
      'other': 'syllable',
    });
    String _temp2 = intl.Intl.selectLogic(place, {
      'first': ' at the start',
      'last': ' at the end',
      'middle': ' in the middle',
      'other': '',
    });
    return 'Find the $_temp0 with this $_temp1$_temp2';
  }

  @override
  String promptAllWithPart(String part, String target, String place) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'image': 'pictures',
      'other': 'words',
    });
    String _temp1 = intl.Intl.selectLogic(part, {
      'letter': 'letter',
      'other': 'syllable',
    });
    String _temp2 = intl.Intl.selectLogic(place, {
      'first': ' at the start',
      'last': ' at the end',
      'middle': ' in the middle',
      'other': '',
    });
    return 'Find all $_temp0 with this $_temp1$_temp2.';
  }

  @override
  String get promptMayBeNone => 'There may be none.';

  @override
  String get fallingHintUseShift => 'Press it together with Shift';

  @override
  String get fallingHintReleaseShift => 'Release Shift and check Caps Lock';

  @override
  String fallingHintSwitchLayout(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'uk': 'Ukrainian',
      'en': 'English',
      'tr': 'Turkish',
      'other': '$language',
    });
    return 'Switch the keyboard layout to $_temp0';
  }
}
