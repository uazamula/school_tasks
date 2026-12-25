import 'task_content.dart';

class MatchingPair {
  const MatchingPair({
    required this.left,
    required this.right,
    this.partKey,
    this.fittingKeys = const {},
  });

  final TaskContent left;
  final TaskContent right;

  /// Нормалізований склад чи літера цієї пари; null — пара без частини слова.
  final String? partKey;

  /// Усі частини слова пари, які теж були б правильною відповіддю.
  final Set<String> fittingKeys;
}
