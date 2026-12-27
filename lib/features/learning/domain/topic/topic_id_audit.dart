import '../../../../core/preferences/preference_keys.dart';
import 'learning_node.dart';

/// Перевірка ids тем і вузлів дерева. Чиста логіка.
abstract final class TopicIdAudit {
  static final RegExp _format = RegExp(r'^[a-z0-9]+(_[a-z0-9]+)*$');

  /// Ids, з якими ключ результату збігся б із ключем налаштування.
  static final Set<String> reservedIds = {
    for (final key in [
      PreferenceKeys.topicResultDisplay,
      PreferenceKeys.topicResultAttempt,
    ])
      key.substring(PreferenceKeys.topicResultPrefix.length),
  };

  /// [topicIds]: ключ реєстру тем → Topic.id.
  static ({List<String> errors, List<String> warnings}) run({
    required List<LearningNode> nodes,
    required Map<String, String> topicIds,
  }) {
    final errors = <String>[];
    final warnings = <String>[];
    final nodeIds = <String>{};
    final treeTopicIds = <String>{};

    void visit(LearningNode node) {
      if (!nodeIds.add(node.id)) errors.add('дублікат id вузла: ${node.id}');

      if (node.isTopic) {
        treeTopicIds.add(node.id);
        if (!topicIds.containsKey(node.id)) {
          errors.add('немає теми для вузла: ${node.id}');
        }
      }

      node.children.forEach(visit);
    }

    nodes.forEach(visit);

    for (final MapEntry(:key, value: id) in topicIds.entries) {
      if (key != id) errors.add('ключ "$key" не збігається з Topic.id "$id"');
      if (reservedIds.contains(id)) errors.add('зарезервований id: $id');
      if (!_format.hasMatch(id)) warnings.add('незвичний формат id: $id');
      if (!treeTopicIds.contains(key))
        warnings.add('теми немає в дереві: $key');
    }

    return (errors: errors, warnings: warnings);
  }

  /// Ids зі сховища, для яких уже немає тем.
  static Set<String> unknownStoredIds({
    required Set<String> keys,
    required Set<String> knownIds,
  }) {
    final result = <String>{};

    for (final key in keys) {
      for (final prefix in [
        PreferenceKeys.topicResultPrefix,
        PreferenceKeys.topicStreakPrefix,
      ]) {
        if (!key.startsWith(prefix)) continue;

        final id = key.substring(prefix.length);
        if (!reservedIds.contains(id) && !knownIds.contains(id)) {
          result.add(id);
        }
      }
    }

    return result;
  }
}
