import 'package:flutter/material.dart';

import '../../../../../core/extensions/context_extension.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../domain/tasks/content/audio_content.dart';
import '../../../domain/tasks/content/math_content.dart';
import '../../../domain/tasks/content/task_content.dart';
import '../shared/math_content_widget.dart';
import '../shared/task_audio_widget.dart';

typedef ImageContentBuilder = Widget Function(ImageContent content);
typedef TextContentBuilder =
    Widget Function(TextContent content, TextStyle? textStyle);

/// Перетворює [TaskContent] умови завдання на віджети.
class PromptContentBuilder {
  const PromptContentBuilder();

  /// Візуальний контент масштабується разом із доступним простором.
  static bool isVisual(TaskContent content) {
    return content is ImageContent ||
        content is GridContent ||
        content is EmojiContent;
  }

  /// Контент один під одним на всю ширину (для нескролованого
  /// невізуального та скролованого вмісту).
  Widget buildColumn(
    BuildContext context,
    List<TaskContent> content,
    TextStyle? textStyle,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in content) ...[
          build(context, item, textStyle, fullWidthText: true),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  /// Контент, що масштабується під доступний простір.
  Widget buildScalable(
    BuildContext context,
    List<TaskContent> content,
    TextStyle? textStyle,
  ) {
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in content) ...[
              build(context, item, textStyle, fullWidthText: false),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }

  /// Відступ підсвічування навколо обʼєкта з аудіо.
  static const double _audioPadding = 6;

  /// Один елемент контенту; якщо до нього привʼязане аудіо — натискання
  /// на елемент відтворює його.
  Widget build(
    BuildContext context,
    TaskContent content,
    TextStyle? textStyle, {
    bool fullWidthText = false,
    ImageContentBuilder? imageBuilder,
    TextContentBuilder? textBuilder,
  }) {
    final audio = content.audio;

    final built = _buildBase(
      context,
      content,
      textStyle,
      // Натискна область не розтягується на весь рядок.
      fullWidthText: fullWidthText && audio == null,
      imageBuilder: imageBuilder,
      textBuilder: textBuilder,
    );

    if (audio == null) return built;

    return Center(
      heightFactor: 1,
      child: TaskAudioWidget(
        content: audio,
        interactive: true,
        showIcon: false,
        child: Padding(
          padding: const EdgeInsets.all(_audioPadding),
          child: built,
        ),
      ),
    );
  }

  Widget _buildBase(
    BuildContext context,
    TaskContent content,
    TextStyle? textStyle, {
    ImageContentBuilder? imageBuilder,
    bool fullWidthText = false,
    TextContentBuilder? textBuilder,
  }) {
    if (content is TextContent) {
      if (textBuilder != null) return textBuilder(content, textStyle);
      final text = Text(
        content.text,
        style: textStyle,
        textAlign: TextAlign.center,
        softWrap: true,
      );

      if (fullWidthText) {
        return SizedBox(width: double.infinity, child: text);
      }

      return text;
    }

    if (content is AudioContent) {
      return TaskAudioWidget(content: content);
    }

    if (content is ImageContent) {
      if (imageBuilder != null) return imageBuilder(content);
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: double.infinity),
        child: Image.asset(content.imagePath, fit: BoxFit.contain),
      );
    }

    if (content is MathContent) {
      return MathContentWidget(
        expression: content.expression,
        style: textStyle,
      );
    }

    if (content is GridContent) {
      return _buildGrid(content);
    }

    if (content is EmojiContent) {
      // Емодзі не залежить від масштабу тексту й має власну висоту рядка,
      // бо шрифт емодзі на Android вищий за стандартний рядок.
      return Text(
        content.emoji,
        textAlign: TextAlign.center,
        textScaler: TextScaler.noScaling,
        style: (textStyle ?? const TextStyle()).copyWith(
          fontSize: 164,
          height: 1.3,
        ),
        strutStyle: const StrutStyle(
          fontSize: 164,
          height: 1.3,
          forceStrutHeight: true,
        ),
        textHeightBehavior: const TextHeightBehavior(
          leadingDistribution: TextLeadingDistribution.even,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildGrid(GridContent content) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        const spacing = AppSpacing.md;

        final horizontalSpacing = spacing * (content.columns - 1);

        final availableWidth = maxWidth - horizontalSpacing;

        if (availableWidth <= 0) {
          return const SizedBox.shrink();
        }

        final cellSize = availableWidth / content.columns;

        final width = cellSize * content.columns + horizontalSpacing;

        final height = cellSize * content.rows + spacing * (content.rows - 1);

        return SizedBox(
          width: width,
          height: height,
          child: GridView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: content.columns,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: 1,
            ),
            itemCount: content.rows * content.columns,
            itemBuilder: (context, index) {
              return SizedBox(
                width: cellSize,
                height: cellSize,
                child: build(context, content.item, null),
              );
            },
          ),
        );
      },
    );
  }

  String _textOf(BuildContext context, TextContent content) =>
      content is PromptTextContent
      ? content.resolve(context.l10n)
      : content.text;
}
