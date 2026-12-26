import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/learning/domain/evaluation/grade_scale.dart';
import '../../features/learning/domain/evaluation/saved_streak.dart';
import '../../features/learning/domain/evaluation/topic_result_attempt.dart';
import '../../features/learning/domain/evaluation/topic_result_display.dart';
import '../../features/learning/domain/results/topic_result.dart';
import '../../features/profile/model/user_profile.dart';
import '../config/app_config.dart';
import '../statistics/usage_statistics.dart';
import '../theme/theme_app_theme_choice.dart';
import 'preference_keys.dart';
import 'preference_values.dart';

class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  ThemeMode getThemeMode() {
    final value = _prefs.getString(PreferenceKeys.themeMode);

    switch (value) {
      case PreferenceValues.light:
        return ThemeMode.light;

      case PreferenceValues.dark:
        return ThemeMode.dark;

      default:
        return ThemeMode.system;
    }
  }

  Future<bool> setThemeMode(ThemeMode mode) {
    return _prefs.setString(PreferenceKeys.themeMode, switch (mode) {
      ThemeMode.light => PreferenceValues.light,
      ThemeMode.dark => PreferenceValues.dark,
      ThemeMode.system => PreferenceValues.system,
    });
  }

  /// null — користувач ще не обирав мову.
  Locale? getLocale() {
    final languageCode = _prefs.getString(PreferenceKeys.languageCode);

    return languageCode == null ? null : Locale(languageCode);
  }

  Future<bool> setLocale(Locale locale) {
    return _prefs.setString(PreferenceKeys.languageCode, locale.languageCode);
  }

  /// null означає, що користувач ще не обирав (діє значення за замовчуванням).
  GradeScale? getGradeScale() {
    final value = _prefs.getString(PreferenceKeys.gradeScale);

    return switch (value) {
      PreferenceValues.gradeScaleHundred => GradeScale.hundred,
      PreferenceValues.gradeScaleTwelve => GradeScale.twelve,
      PreferenceValues.gradeScaleVisual => GradeScale.visual,
      PreferenceValues.gradeScaleEmoji => GradeScale.emoji,
      _ => null,
    };
  }

  Future<bool> setGradeScale(GradeScale scale) {
    return _prefs.setString(PreferenceKeys.gradeScale, switch (scale) {
      GradeScale.hundred => PreferenceValues.gradeScaleHundred,
      GradeScale.twelve => PreferenceValues.gradeScaleTwelve,
      GradeScale.visual => PreferenceValues.gradeScaleVisual,
      GradeScale.emoji => PreferenceValues.gradeScaleEmoji,
    });
  }

  UserProfile getUserProfile() {
    return UserProfile(
      name: _prefs.getString(PreferenceKeys.profileName) ?? 'Користувач',
      avatar: _prefs.getString(PreferenceKeys.profileAvatar) ?? '🙂',
    );
  }

  Future<bool> setUserProfile(UserProfile profile) async {
    final nameSaved = await _prefs.setString(
      PreferenceKeys.profileName,
      profile.name,
    );

    final avatarSaved = await _prefs.setString(
      PreferenceKeys.profileAvatar,
      profile.avatar,
    );

    return nameSaved && avatarSaved;
  }

  UsageStatistics getUsageStatistics() {
    return UsageStatistics(
      totalUsage: Duration(
        seconds: _prefs.getInt(PreferenceKeys.usageTotalSeconds) ?? 0,
      ),
      todayUsage: Duration(
        seconds: _prefs.getInt(PreferenceKeys.usageTodaySeconds) ?? 0,
      ),
    );
  }

  Future<void> setUsageStatistics(
    UsageStatistics statistics,
    DateTime todayDate,
  ) async {
    await _prefs.setInt(
      PreferenceKeys.usageTotalSeconds,
      statistics.totalUsage.inSeconds,
    );

    await _prefs.setInt(
      PreferenceKeys.usageTodaySeconds,
      statistics.todayUsage.inSeconds,
    );

    await _prefs.setString(
      PreferenceKeys.usageDate,
      todayDate.toIso8601String(),
    );
  }

  DateTime? getUsageDate() {
    final value = _prefs.getString(PreferenceKeys.usageDate);

    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value);
  }

  DateTime? getUsageTodayDate() {
    final value = _prefs.getString(PreferenceKeys.usageDate);

    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value);
  }

  TopicResult? getTopicResult(String topicId) {
    final value = _prefs.getString(PreferenceKeys.topicResult(topicId));

    if (value == null) {
      return null;
    }

    try {
      final json = jsonDecode(value) as Map<String, dynamic>;

      return TopicResult.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<bool> setTopicResult(String topicId, TopicResult result) {
    return _prefs.setString(
      PreferenceKeys.topicResult(topicId),
      jsonEncode(result.toJson()),
    );
  }

  SavedStreak? getSavedStreak(String topicId) {
    return SavedStreak.decode(
      _prefs.getStringList(PreferenceKeys.topicStreak(topicId)),
    );
  }

  Future<bool> setSavedStreak(String topicId, SavedStreak value) {
    return _prefs.setStringList(
      PreferenceKeys.topicStreak(topicId),
      value.encode(),
    );
  }

  Future<bool> clearSavedStreak(String topicId) {
    return _prefs.remove(PreferenceKeys.topicStreak(topicId));
  }

  Future<bool> clearTopicResult(String topicId) async {
    await clearSavedStreak(topicId);
    return _prefs.remove(PreferenceKeys.topicResult(topicId));
  }

  Future<void> clearLearningData() async {
    // Ці налаштування мають той самий префікс, але це не результати.
    const settings = {
      PreferenceKeys.topicResultDisplay,
      PreferenceKeys.topicResultAttempt,
    };

    final keys = _prefs
        .getKeys()
        .where(
          (key) =>
              key.startsWith(PreferenceKeys.topicStreakPrefix) ||
              key.startsWith(PreferenceKeys.topicResultPrefix) &&
                  !settings.contains(key),
        )
        .toList();

    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  /// null — користувач ще не обирав (діє значення профілю).
  TopicResultDisplay? getTopicResultDisplay() {
    return switch (_prefs.getString(PreferenceKeys.topicResultDisplay)) {
      PreferenceValues.topicResultDisplayGrade => TopicResultDisplay.grade,
      PreferenceValues.topicResultDisplayDuration =>
        TopicResultDisplay.duration,
      PreferenceValues.topicResultDisplayGradeAndDuration =>
        TopicResultDisplay.gradeAndDuration,
      _ => null,
    };
  }

  Future<bool> setTopicResultDisplay(TopicResultDisplay display) {
    return _prefs.setString(
      PreferenceKeys.topicResultDisplay,
      switch (display) {
        TopicResultDisplay.grade => PreferenceValues.topicResultDisplayGrade,
        TopicResultDisplay.duration =>
          PreferenceValues.topicResultDisplayDuration,
        TopicResultDisplay.gradeAndDuration =>
          PreferenceValues.topicResultDisplayGradeAndDuration,
      },
    );
  }

  /// Ідентифікатори вузлів, які користувач згорнув.
  Set<String> getCollapsedLearningNodeIds() {
    return _prefs
            .getStringList(PreferenceKeys.collapsedLearningNodeIds)
            ?.toSet() ??
        {};
  }

  Future<bool> setCollapsedLearningNodeIds(Set<String> ids) {
    return _prefs.setStringList(
      PreferenceKeys.collapsedLearningNodeIds,
      ids.toList(),
    );
  }

  /// null — користувач ще не обирав (діє значення профілю).
  bool? getServiceSoundsEnabled() {
    return _prefs.getBool(PreferenceKeys.serviceSoundsEnabled);
  }

  Future<bool> setServiceSoundsEnabled(bool enabled) {
    return _prefs.setBool(PreferenceKeys.serviceSoundsEnabled, enabled);
  }

  /// null — користувач ще не обирав (діє значення профілю).
  AppThemeChoice? getThemeChoice() {
    return AppThemeChoice.values.asNameMap()[_prefs.getString(
      PreferenceKeys.themeMode,
    )];
  }

  Future<bool> setThemeChoice(AppThemeChoice choice) {
    return _prefs.setString(PreferenceKeys.themeMode, choice.name);
  }

  bool getKidsUiEnabled() {
    return _prefs.getBool(PreferenceKeys.kidsUiEnabled) ??
        AppConfig.kidsUiDefault;
  }

  Future<bool> setKidsUiEnabled(bool enabled) {
    return _prefs.setBool(PreferenceKeys.kidsUiEnabled, enabled);
  }

  /// null означає, що користувач ще не обирав (діє значення за замовчуванням).
  TopicResultAttempt? getTopicResultAttempt() {
    final value = _prefs.getString(PreferenceKeys.topicResultAttempt);

    return TopicResultAttempt.values.asNameMap()[value];
  }

  Future<bool> setTopicResultAttempt(TopicResultAttempt attempt) {
    return _prefs.setString(PreferenceKeys.topicResultAttempt, attempt.name);
  }

  /// Скидає вибір користувача: далі діють значення профілю.
  /// Мова і дитячий режим не чіпаються.
  Future<void> resetUiSettings() async {
    await _prefs.remove(PreferenceKeys.themeMode);
    await _prefs.remove(PreferenceKeys.gradeScale);
    await _prefs.remove(PreferenceKeys.topicResultAttempt);
    await _prefs.remove(PreferenceKeys.topicResultDisplay);
    await _prefs.remove(PreferenceKeys.serviceSoundsEnabled);
  }
}
