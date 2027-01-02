import 'package:flutter/material.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../domain/results/topic_result.dart';
import '../../../domain/topic/learning_node.dart';
import '../../../domain/topic/learning_node_style.dart';
import '../../../domain/topic/learning_node_type.dart';
import '../result/topic_result_indicator.dart';
import 'topic_tile.dart';

class LearningNodeWidget extends StatelessWidget {
  const LearningNodeWidget({
    super.key,
    required this.node,
    this.level = 0,
    this.onTopicPressed,
    this.getTopicResult,
    this.isNodeExpanded,
    this.onExpansionChanged,
    this.kidsMode = false,
    this.inheritedStyle = const LearningNodeStyle(),
  });

  /// Дитячий режим: більші плитки тем.
  final bool kidsMode;

  final LearningNode node;
  final int level;
  final ValueChanged<LearningNode>? onTopicPressed;
  final TopicResult? Function(String topicId)? getTopicResult;

  final bool Function(String nodeId)? isNodeExpanded;
  final ValueChanged<String>? onExpansionChanged;

  /// Стиль, успадкований від батьківських вузлів.
  final LearningNodeStyle inheritedStyle;

  /// Власний стиль вузла, доповнений успадкованим.
  LearningNodeStyle get _style => node.style.inheritFrom(inheritedStyle);

  @override
  Widget build(BuildContext context) {
    final expanded = isNodeExpanded?.call(node.id) ?? true;

    return Padding(
      padding: EdgeInsets.only(
        left: _getLeftPadding(),
        bottom: kidsMode ? AppSpacing.md : AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildNode(context, expanded),

          if (node.hasChildren && expanded)
            ...node.children.map(
              (child) => LearningNodeWidget(
                node: child,
                level: level + 1,
                inheritedStyle: _style,
                onTopicPressed: onTopicPressed,
                getTopicResult: getTopicResult,
                isNodeExpanded: isNodeExpanded,
                onExpansionChanged: onExpansionChanged,
                kidsMode: kidsMode,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNode(BuildContext context, bool expanded) {
    switch (node.type) {
      case LearningNodeType.knowledgeLevel:
        return _buildExpandableNode(
          expanded: expanded,
          child: Text(node.titleKey, style: AppTextStyles.headline),
        );

      case LearningNodeType.section:
        return _buildExpandableNode(
          expanded: expanded,
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(node.titleKey, style: AppTextStyles.title),
          ),
        );

      case LearningNodeType.topic:
        return _buildTopicCard(context);
    }
  }

  Widget _buildTopicCard(BuildContext context) {
    return TopicTile(
      kidsMode: kidsMode,
      onTap: () => onTopicPressed?.call(node),
      result: TopicResultIndicator(
        result: getTopicResult?.call(node.id),
        kidsMode: kidsMode,
      ),
      titleContent: node.titleContent,
      fallbackTitle: node.titleKey,
      style: _style,
    );
  }

  Widget _buildExpandableNode({required bool expanded, required Widget child}) {
    if (!node.hasChildren) {
      return child;
    }

    return InkWell(
      onTap: () => onExpansionChanged?.call(node.id),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            expanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(child: child),
        ],
      ),
    );
  }

  double _getLeftPadding() {
    if (kidsMode) return 0;
    if (node.type == LearningNodeType.topic) {
      return (level - 1).clamp(0, double.infinity) * AppSpacing.lg;
    }

    return level * AppSpacing.lg;
  }
}
