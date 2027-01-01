import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
    Locale('uk'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'School Tasks'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @ukrainian.
  ///
  /// In en, this message translates to:
  /// **'Українська'**
  String get ukrainian;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @turkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get turkish;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @defaultUserName.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get defaultUserName;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @editAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change avatar'**
  String get editAvatar;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @usageTime.
  ///
  /// In en, this message translates to:
  /// **'Usage time'**
  String get usageTime;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get notAvailable;

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hoursShort;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get minutesShort;

  /// No description provided for @secondsShort.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get secondsShort;

  /// No description provided for @todayUsageTime.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayUsageTime;

  /// No description provided for @totalUsageTime.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalUsageTime;

  /// No description provided for @themeGentle.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get themeGentle;

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// No description provided for @sectionResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get sectionResults;

  /// No description provided for @sectionData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get sectionData;

  /// No description provided for @kidsUiTitle.
  ///
  /// In en, this message translates to:
  /// **'Kids interface'**
  String get kidsUiTitle;

  /// No description provided for @kidsUiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simplified view for preschoolers'**
  String get kidsUiSubtitle;

  /// No description provided for @serviceSounds.
  ///
  /// In en, this message translates to:
  /// **'Interface sounds'**
  String get serviceSounds;

  /// No description provided for @gradeScale.
  ///
  /// In en, this message translates to:
  /// **'Grading scale'**
  String get gradeScale;

  /// No description provided for @gradeScaleHundred.
  ///
  /// In en, this message translates to:
  /// **'100-point'**
  String get gradeScaleHundred;

  /// No description provided for @gradeScaleTwelve.
  ///
  /// In en, this message translates to:
  /// **'12-point'**
  String get gradeScaleTwelve;

  /// No description provided for @gradeScaleVisual.
  ///
  /// In en, this message translates to:
  /// **'Visual'**
  String get gradeScaleVisual;

  /// No description provided for @gradeScaleEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get gradeScaleEmoji;

  /// No description provided for @resultDisplay.
  ///
  /// In en, this message translates to:
  /// **'Result display'**
  String get resultDisplay;

  /// No description provided for @resultDisplayGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade only'**
  String get resultDisplayGrade;

  /// No description provided for @resultDisplayDuration.
  ///
  /// In en, this message translates to:
  /// **'Time only'**
  String get resultDisplayDuration;

  /// No description provided for @resultDisplayGradeAndDuration.
  ///
  /// In en, this message translates to:
  /// **'Grade + time'**
  String get resultDisplayGradeAndDuration;

  /// No description provided for @resultAttempt.
  ///
  /// In en, this message translates to:
  /// **'Result on the tile'**
  String get resultAttempt;

  /// No description provided for @resultAttemptCurrent.
  ///
  /// In en, this message translates to:
  /// **'Latest attempt'**
  String get resultAttemptCurrent;

  /// No description provided for @resultAttemptBest.
  ///
  /// In en, this message translates to:
  /// **'Best attempt'**
  String get resultAttemptBest;

  /// No description provided for @clearResults.
  ///
  /// In en, this message translates to:
  /// **'Clear learning results'**
  String get clearResults;

  /// No description provided for @clearResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear results?'**
  String get clearResultsTitle;

  /// No description provided for @clearResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'All topic results, including the best ones, will be permanently deleted.'**
  String get clearResultsMessage;

  /// No description provided for @clearResultsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, clear'**
  String get clearResultsConfirm;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @resultsCleared.
  ///
  /// In en, this message translates to:
  /// **'Learning results cleared'**
  String get resultsCleared;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Restore default settings'**
  String get resetSettings;

  /// No description provided for @resetSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore settings?'**
  String get resetSettingsTitle;

  /// No description provided for @resetSettingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Theme, grading scale, result display and sounds will return to their defaults. Language and interface mode will not change.'**
  String get resetSettingsMessage;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @treeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the topic tree: {error}'**
  String treeLoadError(String error);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @exitAction.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitAction;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorMessage(Object error);

  /// No description provided for @parentGateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Multiply:\n{a} by {b}'**
  String parentGateQuestion(Object a, Object b);

  /// No description provided for @numberSix.
  ///
  /// In en, this message translates to:
  /// **'six'**
  String get numberSix;

  /// No description provided for @numberSeven.
  ///
  /// In en, this message translates to:
  /// **'seven'**
  String get numberSeven;

  /// No description provided for @numberEight.
  ///
  /// In en, this message translates to:
  /// **'eight'**
  String get numberEight;

  /// No description provided for @numberNine.
  ///
  /// In en, this message translates to:
  /// **'nine'**
  String get numberNine;

  /// No description provided for @finishAndSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish and save?'**
  String get finishAndSaveTitle;

  /// No description provided for @exitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the topic?'**
  String get exitTitle;

  /// No description provided for @resultWillBeLost.
  ///
  /// In en, this message translates to:
  /// **'Your current progress will be lost.'**
  String get resultWillBeLost;

  /// No description provided for @topicNotPlayed.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t played this topic yet.'**
  String get topicNotPlayed;

  /// No description provided for @scoringRulesBelow.
  ///
  /// In en, this message translates to:
  /// **'The grading rules are below.'**
  String get scoringRulesBelow;

  /// No description provided for @noBestAttempt.
  ///
  /// In en, this message translates to:
  /// **'There is no passed best attempt yet.'**
  String get noBestAttempt;

  /// No description provided for @resetResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset the result?'**
  String get resetResultTitle;

  /// No description provided for @resetResultMessage.
  ///
  /// In en, this message translates to:
  /// **'The latest and best results for this topic will be permanently deleted.'**
  String get resetResultMessage;

  /// No description provided for @dateLine.
  ///
  /// In en, this message translates to:
  /// **'Date: {value}'**
  String dateLine(Object value);

  /// No description provided for @scoreLine.
  ///
  /// In en, this message translates to:
  /// **'Score: {value}'**
  String scoreLine(Object value);

  /// No description provided for @passedLine.
  ///
  /// In en, this message translates to:
  /// **'Passed: {value}'**
  String passedLine(Object value);

  /// No description provided for @tasksLine.
  ///
  /// In en, this message translates to:
  /// **'Tasks completed: {done} of {total}'**
  String tasksLine(Object done, Object total);

  /// No description provided for @accuracyLine.
  ///
  /// In en, this message translates to:
  /// **'Accuracy: {correct} of {total} ({percent})'**
  String accuracyLine(Object correct, Object percent, Object total);

  /// No description provided for @durationLine.
  ///
  /// In en, this message translates to:
  /// **'Time: {value}'**
  String durationLine(Object value);

  /// No description provided for @streakLine.
  ///
  /// In en, this message translates to:
  /// **'Streak: {value}'**
  String streakLine(Object value);

  /// No description provided for @pairsLine.
  ///
  /// In en, this message translates to:
  /// **'Pairs matched: {value}'**
  String pairsLine(Object value);

  /// No description provided for @howGraded.
  ///
  /// In en, this message translates to:
  /// **'How the grade is calculated'**
  String get howGraded;

  /// No description provided for @gradingSettings.
  ///
  /// In en, this message translates to:
  /// **'Grading settings'**
  String get gradingSettings;

  /// No description provided for @passingConditions.
  ///
  /// In en, this message translates to:
  /// **'Passing conditions'**
  String get passingConditions;

  /// No description provided for @lastAttemptResults.
  ///
  /// In en, this message translates to:
  /// **'Latest attempt details'**
  String get lastAttemptResults;

  /// No description provided for @minAccuracyLine.
  ///
  /// In en, this message translates to:
  /// **'Minimum accuracy: {value}'**
  String minAccuracyLine(Object value);

  /// No description provided for @maxTimeLine.
  ///
  /// In en, this message translates to:
  /// **'Maximum time: {value}'**
  String maxTimeLine(Object value);

  /// No description provided for @maxFailuresLine.
  ///
  /// In en, this message translates to:
  /// **'Maximum mistakes: {value}'**
  String maxFailuresLine(Object value);

  /// No description provided for @maxFailuresActualLine.
  ///
  /// In en, this message translates to:
  /// **'Maximum mistakes: {max} (actual: {actual})'**
  String maxFailuresActualLine(Object actual, Object max);

  /// No description provided for @accuracyWeightLine.
  ///
  /// In en, this message translates to:
  /// **'Accuracy: weight {value}'**
  String accuracyWeightLine(Object value);

  /// No description provided for @timeWeightLine.
  ///
  /// In en, this message translates to:
  /// **'Time: weight {value}'**
  String timeWeightLine(Object value);

  /// No description provided for @targetTimeLine.
  ///
  /// In en, this message translates to:
  /// **'Target time: {value}'**
  String targetTimeLine(Object value);

  /// No description provided for @timeLimitLine.
  ///
  /// In en, this message translates to:
  /// **'Criterion time limit: {value}'**
  String timeLimitLine(Object value);

  /// No description provided for @noCriteria.
  ///
  /// In en, this message translates to:
  /// **'No criteria with a positive weight.'**
  String get noCriteria;

  /// No description provided for @completionReasonLine.
  ///
  /// In en, this message translates to:
  /// **'Finished because: {value}'**
  String completionReasonLine(Object value);

  /// No description provided for @noEvaluationDetails.
  ///
  /// In en, this message translates to:
  /// **'No detailed calculation for this attempt.'**
  String get noEvaluationDetails;

  /// No description provided for @criteriaCalculation.
  ///
  /// In en, this message translates to:
  /// **'Calculation by criteria'**
  String get criteriaCalculation;

  /// No description provided for @criterionAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get criterionAccuracy;

  /// No description provided for @criterionTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get criterionTime;

  /// No description provided for @actualAccuracyLine.
  ///
  /// In en, this message translates to:
  /// **'Actual accuracy: {value}'**
  String actualAccuracyLine(Object value);

  /// No description provided for @actualTimeLine.
  ///
  /// In en, this message translates to:
  /// **'Actual time: {value}'**
  String actualTimeLine(Object value);

  /// No description provided for @criterionScoreLine.
  ///
  /// In en, this message translates to:
  /// **'Criterion score: {value}'**
  String criterionScoreLine(Object value);

  /// No description provided for @criterionWeightLine.
  ///
  /// In en, this message translates to:
  /// **'Weight in final grade: {value}'**
  String criterionWeightLine(Object value);

  /// No description provided for @contributionLine.
  ///
  /// In en, this message translates to:
  /// **'Contribution to final grade: {value}'**
  String contributionLine(Object value);

  /// No description provided for @criteriaScoreLine.
  ///
  /// In en, this message translates to:
  /// **'Score by criteria: {value}'**
  String criteriaScoreLine(Object value);

  /// No description provided for @attemptNotPassed.
  ///
  /// In en, this message translates to:
  /// **'Final attempt result: 0, topic not passed.'**
  String get attemptNotPassed;

  /// No description provided for @passingCheck.
  ///
  /// In en, this message translates to:
  /// **'Passing conditions check'**
  String get passingCheck;

  /// No description provided for @noExtraConditions.
  ///
  /// In en, this message translates to:
  /// **'No additional passing conditions.'**
  String get noExtraConditions;

  /// No description provided for @conditionMet.
  ///
  /// In en, this message translates to:
  /// **'met'**
  String get conditionMet;

  /// No description provided for @conditionNotMet.
  ///
  /// In en, this message translates to:
  /// **'not met'**
  String get conditionNotMet;

  /// No description provided for @reasonCompleted.
  ///
  /// In en, this message translates to:
  /// **'All tasks completed'**
  String get reasonCompleted;

  /// No description provided for @reasonFailureLimit.
  ///
  /// In en, this message translates to:
  /// **'Mistake limit reached'**
  String get reasonFailureLimit;

  /// No description provided for @reasonEdge.
  ///
  /// In en, this message translates to:
  /// **'Reached the edge of the play area'**
  String get reasonEdge;

  /// No description provided for @reasonQuit.
  ///
  /// In en, this message translates to:
  /// **'Ended by the player'**
  String get reasonQuit;

  /// No description provided for @retryLabel.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get retryLabel;

  /// No description provided for @timeExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get timeExpiredTitle;

  /// No description provided for @timeExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'The time for this topic has ended.'**
  String get timeExpiredMessage;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached!'**
  String get goalReached;

  /// No description provided for @newRecord.
  ///
  /// In en, this message translates to:
  /// **'New record!'**
  String get newRecord;

  /// No description provided for @gameOver.
  ///
  /// In en, this message translates to:
  /// **'Game over'**
  String get gameOver;

  /// No description provided for @gameStreakLine.
  ///
  /// In en, this message translates to:
  /// **'Streak this game: {value}'**
  String gameStreakLine(Object value);

  /// No description provided for @gameStreakOfGoalLine.
  ///
  /// In en, this message translates to:
  /// **'Streak this game: {value} of {goal}'**
  String gameStreakOfGoalLine(Object goal, Object value);

  /// No description provided for @goalLine.
  ///
  /// In en, this message translates to:
  /// **'Goal: {value}'**
  String goalLine(Object value);

  /// No description provided for @recordLine.
  ///
  /// In en, this message translates to:
  /// **'Record: {value}'**
  String recordLine(Object value);

  /// No description provided for @exitSavedStreakContinues.
  ///
  /// In en, this message translates to:
  /// **'The result will be saved and the streak will continue next time.'**
  String get exitSavedStreakContinues;

  /// No description provided for @exitStreakSaved.
  ///
  /// In en, this message translates to:
  /// **'The streak will be saved.'**
  String get exitStreakSaved;

  /// No description provided for @exitSavedWithoutStreak.
  ///
  /// In en, this message translates to:
  /// **'The result will be saved, but the current streak will not.'**
  String get exitSavedWithoutStreak;

  /// No description provided for @exitSaved.
  ///
  /// In en, this message translates to:
  /// **'The result will be saved.'**
  String get exitSaved;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @unlimitedMistakes.
  ///
  /// In en, this message translates to:
  /// **'Unlimited mistakes'**
  String get unlimitedMistakes;

  /// No description provided for @mistakesLeft.
  ///
  /// In en, this message translates to:
  /// **'Mistakes left: {count}'**
  String mistakesLeft(Object count);

  /// No description provided for @streakTooltip.
  ///
  /// In en, this message translates to:
  /// **'Current streak: {current}, best: {best}'**
  String streakTooltip(Object best, Object current);

  /// No description provided for @promptBuildWord.
  ///
  /// In en, this message translates to:
  /// **'Build the word'**
  String get promptBuildWord;

  /// No description provided for @promptTypeWord.
  ///
  /// In en, this message translates to:
  /// **'Type the word'**
  String get promptTypeWord;

  /// No description provided for @promptHowMuch.
  ///
  /// In en, this message translates to:
  /// **'How much is it?'**
  String get promptHowMuch;

  /// No description provided for @promptCountItems.
  ///
  /// In en, this message translates to:
  /// **'How many items are in the picture?'**
  String get promptCountItems;

  /// No description provided for @promptFind.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get promptFind;

  /// No description provided for @promptFindAll.
  ///
  /// In en, this message translates to:
  /// **'Find all'**
  String get promptFindAll;

  /// No description provided for @promptFindAny.
  ///
  /// In en, this message translates to:
  /// **'Find any'**
  String get promptFindAny;

  /// No description provided for @promptListen.
  ///
  /// In en, this message translates to:
  /// **'Listen and find the right answer'**
  String get promptListen;

  /// No description provided for @promptImageToWord.
  ///
  /// In en, this message translates to:
  /// **'Which word matches the picture?'**
  String get promptImageToWord;

  /// No description provided for @promptWordToImage.
  ///
  /// In en, this message translates to:
  /// **'Which picture matches the word?'**
  String get promptWordToImage;

  /// No description provided for @promptWordToWord.
  ///
  /// In en, this message translates to:
  /// **'Find the matching word'**
  String get promptWordToWord;

  /// No description provided for @promptFindAnswer.
  ///
  /// In en, this message translates to:
  /// **'Find the right answer'**
  String get promptFindAnswer;

  /// No description provided for @promptFirstPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, letter{Which letter is first?} other{Which syllable is first?}}'**
  String promptFirstPart(String part);

  /// No description provided for @promptLastPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, letter{Which letter is last?} other{Which syllable is last?}}'**
  String promptLastPart(String part);

  /// No description provided for @promptOnePart.
  ///
  /// In en, this message translates to:
  /// **'Choose a {part, select, letter{letter} other{syllable}} from this word'**
  String promptOnePart(String part);

  /// No description provided for @promptAllParts.
  ///
  /// In en, this message translates to:
  /// **'Choose all the {part, select, letter{letters} other{syllables}} of this word'**
  String promptAllParts(String part);

  /// No description provided for @promptSomeParts.
  ///
  /// In en, this message translates to:
  /// **'Choose all the {part, select, letter{letters} other{syllables}} from this word.'**
  String promptSomeParts(String part);

  /// No description provided for @promptOneWithPart.
  ///
  /// In en, this message translates to:
  /// **'Find the {target, select, image{picture} other{word}} with this {part, select, letter{letter} other{syllable}}{place, select, first{ at the start} last{ at the end} middle{ in the middle} other{}}'**
  String promptOneWithPart(String part, String target, String place);

  /// No description provided for @promptAllWithPart.
  ///
  /// In en, this message translates to:
  /// **'Find all {target, select, image{pictures} other{words}} with this {part, select, letter{letter} other{syllable}}{place, select, first{ at the start} last{ at the end} middle{ in the middle} other{}}.'**
  String promptAllWithPart(String part, String target, String place);

  /// No description provided for @promptMayBeNone.
  ///
  /// In en, this message translates to:
  /// **'There may be none.'**
  String get promptMayBeNone;

  /// No description provided for @fallingHintUseShift.
  ///
  /// In en, this message translates to:
  /// **'Press it together with Shift'**
  String get fallingHintUseShift;

  /// No description provided for @fallingHintReleaseShift.
  ///
  /// In en, this message translates to:
  /// **'Release Shift and check Caps Lock'**
  String get fallingHintReleaseShift;

  /// No description provided for @fallingHintSwitchLayout.
  ///
  /// In en, this message translates to:
  /// **'Switch the keyboard layout to {language, select, uk{Ukrainian} en{English} tr{Turkish} other{{language}}}'**
  String fallingHintSwitchLayout(String language);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
