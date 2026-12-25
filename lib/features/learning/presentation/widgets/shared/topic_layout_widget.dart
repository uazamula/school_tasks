import 'package:flutter/material.dart';

import '../../../domain/layout/topic_area_order.dart';
import '../../../domain/layout/topic_layout.dart';
import 'task_interaction_layout.dart';

class TopicLayoutWidget extends StatelessWidget {
  const TopicLayoutWidget({
    super.key,
    required this.layout,
    required this.prompt,
    required this.interaction,
    this.promptOverlay,
    this.dimmed = false,
  });

  final TopicLayout layout;
  final Widget prompt;
  final Widget interaction;
  final Widget? promptOverlay;
  final bool dimmed;

  /// Проміжок між prompt та interaction.
  static const _areaGap = 8.0;

  /// Відступ знизу, лише для нижньої області.
  static const _bottomPadding = 16.0;

  @override
  Widget build(BuildContext context) {
    final bool scrollablePrompt = layout.prompt.scrollable;
    final bool scrollableInteraction = layout.interaction.scrollable;

    final bool interactionHandlesScaling =
        interaction is TaskInteractionScalingBoundary;

    final promptArea = _buildLayoutArea(
      isPrompt: true,
      scrollable: scrollablePrompt,
      child: prompt,
      scaleWhenNotScrollable: true,
    );

    final interactionArea = _buildLayoutArea(
      isPrompt: false,
      scrollable: scrollableInteraction,
      child: interaction,
      scaleWhenNotScrollable: !interactionHandlesScaling,
    );

    final promptFirst = layout.areaOrder == TopicAreaOrder.promptFirst;

    final promptExpanded = Expanded(flex: layout.promptFlex, child: promptArea);
    final interactionExpanded = Expanded(
      flex: layout.interactionFlex,
      child: interactionArea,
    );

    final areas = [
      promptFirst ? promptExpanded : interactionExpanded,
      const SizedBox(height: _areaGap),
      promptFirst ? interactionExpanded : promptExpanded,
    ];

    return Stack(
      children: [
        Column(children: areas),
        if (dimmed && promptOverlay != null) _buildPromptOverlay(),
      ],
    );
  }

  Widget _buildLayoutArea({
    required bool isPrompt,
    required bool scrollable,
    required Widget child,
    required bool scaleWhenNotScrollable,
  }) {
    final promptFirst = layout.areaOrder == TopicAreaOrder.promptFirst;
    final isBottom = isPrompt != promptFirst;
    final bottom = isBottom ? _bottomPadding : 0.0;
    final padding = EdgeInsets.fromLTRB(16, 0, 16, bottom);

    final area = isPrompt
        ? _buildPromptArea(scrollable: scrollable, padding: padding)
        : _buildArea(
            child: child,
            scrollable: scrollable,
            padding: padding,
            scaleWhenNotScrollable: scaleWhenNotScrollable,
          );

    return Opacity(opacity: dimmed ? 0.45 : 1.0, child: area);
  }

  Widget _buildPromptArea({
    required bool scrollable,
    required EdgeInsets padding,
  }) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (scrollable)
          _buildArea(
            child: prompt,
            scrollable: true,
            padding: padding,
            scaleWhenNotScrollable: true,
          )
        else
          Padding(padding: padding, child: prompt),
        if (!dimmed && promptOverlay != null) promptOverlay!,
      ],
    );
  }

  Widget _buildPromptOverlay() {
    return Positioned.fill(child: Center(child: promptOverlay!));
  }

  Widget _buildArea({
    required Widget child,
    required bool scrollable,
    required EdgeInsets padding,
    required bool scaleWhenNotScrollable,
  }) {
    if (scrollable) {
      return Center(
        child: SingleChildScrollView(padding: padding, child: child),
      );
    }

    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (!scaleWhenNotScrollable) {
            return Center(child: child);
          }

          return Center(
            child: FittedBox(fit: BoxFit.contain, child: child),
          );
        },
      ),
    );
  }
}
