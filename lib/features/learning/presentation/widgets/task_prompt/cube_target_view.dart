import 'package:flutter/material.dart';

import '../../../../../core/theme/cube_style.dart';
import '../../../domain/tasks/content/audio_content.dart';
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
  static const double _defaultPictureSide = 160;
  static const double _defaultEmojiSide = 180;

  /// Відступ зображення від країв кубика (частка сторони).
  static const double _picturePadding = 0.08;

  final TargetContent target;
  final TextStyle? textStyle;

  /// Будує саму ціль (з ефектами).
  final Widget Function(TargetContent target, TextStyle? textStyle) builder;

  @override
  Widget build(BuildContext context) {
    final cube = Theme.of(context).extension<CubeStyle>();

    if (cube == null || !target.usesCube) return builder(target, textStyle);

    return LayoutBuilder(
      builder: (context, constraints) {
        final audio = target.target.audio;

        final view = audio == null
            ? _buildCube(context, constraints, cube)
            : _AudioCube(
                audio: audio,
                builder: (playing) =>
                    _buildCube(context, constraints, cube, playing: playing),
              );

        return Center(heightFactor: 1, child: view);
      },
    );
  }

  double get _preferredPictureSide =>
      target.height ??
      (target.target is EmojiContent ? _defaultEmojiSide : _defaultPictureSide);

  Widget _buildCube(
    BuildContext context,
    BoxConstraints constraints,
    CubeStyle cube, {
    bool playing = false,
  }) {
    final item = target.target;
    final isText = item is TextContent;

    final preferred = isText
        ? (target.fontSize ?? _defaultFontSize) / cube.letterScale
        : _preferredPictureSide;

    var side = preferred;
    if (constraints.maxHeight < side) side = constraints.maxHeight;
    if (constraints.maxWidth < side) side = constraints.maxWidth;

    var fontSize = side * cube.letterScale;
    var width = side;

    final style = (textStyle ?? const TextStyle()).copyWith(
      color: cube.normal.content,
      fontWeight: cube.letterWeight,
      fontFamily: cube.fontFamily,
      height: 1.0,
    );

    // Аудіо вже на всьому кубику, тому з вмісту його прибираємо.
    final inner = switch (item) {
      TextContent(:final text) => TextContent(text),
      ImageContent(:final imagePath) => ImageContent(imagePath),
      EmojiContent(:final emoji) => EmojiContent(emoji),
      _ => item,
    };

    if (item is TextContent) {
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

    Widget child = builder(
      TargetContent(
        target: inner,
        effect: target.effect,
        fontSize: fontSize,
        height: target.height,
        frame: TargetFrame.none,
      ),
      style,
    );

    if (!isText) {
      child = Padding(
        padding: EdgeInsets.all(side * _picturePadding),
        child: SizedBox.expand(child: child),
      );
    }

    return SizedBox(
      width: width,
      height: side,
      child: CubeTile(
        style: cube,
        colors: playing ? cube.selected : cube.normal,
        size: side,
        pressed: playing,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.noScaling),
          child: child,
        ),
      ),
    );
  }
}

/// Кубик з озвучкою: перебудовується, коли звук починається чи стихає.
class _AudioCube extends StatefulWidget {
  const _AudioCube({required this.audio, required this.builder});

  final AudioContent audio;
  final Widget Function(bool playing) builder;

  @override
  State<_AudioCube> createState() => _AudioCubeState();
}

class _AudioCubeState extends State<_AudioCube> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    return TaskAudioWidget(
      content: widget.audio,
      showIcon: false,
      highlight: false,
      onPlayingChanged: (playing) {
        if (mounted) setState(() => _playing = playing);
      },
      child: widget.builder(_playing),
    );
  }
}
