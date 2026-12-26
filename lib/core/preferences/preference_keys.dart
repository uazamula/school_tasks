abstract final class PreferenceKeys {
  static const themeMode = 'themeMode';
  static const languageCode = 'languageCode';
  static const gradeScale = 'gradeScale';

  static const profileName = 'profileName';
  static const profileAvatar = 'profileAvatar';

  static const usageTotalSeconds = 'usage_total_seconds';
  static const usageTodaySeconds = 'usage_today_seconds';
  static const usageDate = 'usage_date';

  static const topicResultPrefix = 'topic_result_';

  static String topicResult(String topicId) {
    return '$topicResultPrefix$topicId';
  }

  static const topicStreakPrefix = 'topic_streak_';

  static String topicStreak(String topicId) => '$topicStreakPrefix$topicId';

  static const topicResultDisplay = 'topic_result_display';

  // Стан розгортання рівнів і розділів дерева навчального матеріалу.
  static const collapsedLearningNodeIds = 'collapsed_learning_node_ids';

  // Увімкнення службових звуків.
  static const serviceSoundsEnabled = 'service_sounds_enabled';

  // Увімкнення дитячого інтерфейсу.
  static const kidsUiEnabled = 'kids_ui_enabled';

  // Яку спробу показувати на плитці теми.
  static const topicResultAttempt = 'topic_result_attempt';
}
