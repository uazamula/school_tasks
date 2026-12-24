import 'package:flutter/material.dart';

import '../../../../../core/theme/cube_style.dart';
import '../../../domain/tasks/content/target_content.dart';
import '../../../domain/tasks/content/task_content.dart';
import '../shared/cube_tile.dart';
import '../shared/task_audio_widget.dart';

/// Кладе під ціль умови кубик, якщо тема має [CubeStyle].
class CubeTargetView extends StatelessWidget {
  const CubeTargetView({
    super.key,
    required this.target,
    required this.textStyle,
    required this.builder,
  });

  static const double _defaultFontSize = 64;

  final TargetContent target;
  final TextStyle? textStyle;

  /// Будує саму ціль (з ефектами).
  final Widget Function(TargetContent target, TextStyle? textStyle) builder;

  @override
  Widget build(BuildContext context) {
    final cube = Theme.of(context).extension<CubeStyle>();

    if (cube == null || !target.usesCube) return builder(target, textStyle);

    final item = target.target;
    final audio = item is TextContent ? item.audio : null;

    final view = Center(
      child: LayoutBuilder(
        builder: (context, constraints) =>
            _buildCube(context, constraints, cube),
      ),
    );

    if (audio == null) return view;

    // Натискати можна весь кубик, а не лише літеру.
    return TaskAudioWidget(
      content: audio,
      interactive: true,
      showIcon: false,
      child: view,
    );
  }

  Widget _buildCube(
    BuildContext context,
    BoxConstraints constraints,
    CubeStyle cube,
  ) {
    final preferred = (target.fontSize ?? _defaultFontSize) / cube.letterScale;
    final side = constraints.maxHeight < preferred
        ? constraints.maxHeight
        : preferred;

    var fontSize = side * cube.letterScale;
    var width = side;

    final style = (textStyle ?? const TextStyle()).copyWith(
      color: cube.normal.content,
      fontWeight: cube.letterWeight,
      fontFamily: cube.fontFamily,
      height: 1.0,
    );

    final item = target.target;
    var inner = item;

    if (item is TextContent) {
      // Аудіо вже на всьому кубику.
      inner = TextContent(item.text);

      final painter = TextPainter(
        text: TextSpan(
          text: item.text,
          style: DefaultTextStyle.of(
            context,
          ).style.merge(style.copyWith(fontSize: fontSize)),
        ),
        textDirection: Directionality.of(context),
      )..layout();

      final padding = side * 0.4;
      final needed = painter.width + padding;
      painter.dispose();

      if (needed > width) width = needed;

      // Задовгий текст зменшується, щоб не переноситись.
      if (width > constraints.maxWidth) {
        width = constraints.maxWidth;
        fontSize *= (width - padding) / (needed - padding);
      }
    }

    return SizedBox(
      width: width,
      height: side,
      child: CubeTile(
        style: cube,
        colors: cube.normal,
        size: side,
        pressed: false,
        // Кубик має сталий розмір, тому без системного масштабу тексту.
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.noScaling),
          child: builder(
            TargetContent(
              target: inner,
              effect: target.effect,
              fontSize: fontSize,
              height: target.height,
              frame: TargetFrame.none,
            ),
            style,
          ),
        ),
      ),
    );
  }
}
