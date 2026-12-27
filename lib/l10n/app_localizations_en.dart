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
}
