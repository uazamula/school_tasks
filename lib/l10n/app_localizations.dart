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
