import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../../../core/extensions/context_extension.dart';
import '../../../../../core/theme/cube_style.dart';
import '../../../domain/tasks/content/audio_content.dart';
import 'cube_tile.dart';

class AudioPlaybackController {
  Future<void> Function()? _togglePlayback;
  Future<void> Function()? _playAndWait;
  Future<void> Function()? _stop;

  void attach(
    Future<void> Function() callback, {
    Future<void> Function()? playAndWait,
    Future<void> Function()? stop,
  }) {
    _togglePlayback = callback;
    _playAndWait = playAndWait;
    _stop = stop;
  }

  void detach(Future<void> Function() callback) {
    if (identical(_togglePlayback, callback)) {
      _togglePlayback = null;
      _playAndWait = null;
      _stop = null;
    }
  }

  void toggle() {
    final callback = _togglePlayback;

    if (callback != null) {
      unawaited(callback());
    }
  }

  Future<void> playAndWait() async {
    final callback = _playAndWait;

    if (callback != null) {
      // Запобіжник: звук, що не завершився, не блокує завдання.
      await callback().timeout(const Duration(seconds: 5), onTimeout: () {});
    }
  }

  void dispose() {
    _togglePlayback = null;
    _playAndWait = null;
    _stop = null;
  }

  void stop() {
    final callback = _stop;

    if (callback != null) {
      unawaited(callback());
    }
  }
}

class TaskAudioWidget extends StatefulWidget {
  const TaskAudioWidget({
    super.key,
    required this.content,
    this.isActive = false,
    this.iconColor,
    this.interactive = true,
    this.child,
    this.showIcon = true,
    this.onCompleted,
    this.controller,
    this.stopOnDeactivate = true,
    this.onPlayingChanged,
    this.playIcon = Icons.play_arrow,
    this.stopIcon = Icons.stop,
    this.highlight = true,
    this.size,
  });

  final IconData playIcon;
  final IconData stopIcon;

  /// Викликається, коли відтворення починається (true) або закінчується (false).
  final ValueChanged<bool>? onPlayingChanged;

  final AudioContent content;
  final VoidCallback? onCompleted;

  /// true — аудіо запускається натисканням на віджет.
  /// false — натисканням керує зовнішній віджет або controller.
  final bool interactive;

  /// Керує відтворенням ззовні.
  final bool isActive;

  final Color? iconColor;
  final Widget? child;
  final bool showIcon;
  final AudioPlaybackController? controller;

  /// true — коли isActive змінюється на false, відтворення зупиняється.
  /// false — аудіо, що вже грає, дограє до кінця.
  final bool stopOnDeactivate;

  /// false — без фону й відступу: стан відтворення показує сам child.
  final bool highlight;

  /// Сторона кнопки; null — стандартний розмір.
  final double? size;

  @override
  State<TaskAudioWidget> createState() => _TaskAudioWidgetState();
}

class _TaskAudioWidgetState extends State<TaskAudioWidget> {
  late final AudioPlayer _player;

  late final Future<void> Function() _controllerCallback;

  PlayerState _playerState = PlayerState.stopped;
  String? _currentAudioPath;
  late final Future<void> Function() _playAndWaitCallback;

  Completer<void>? _playbackCompleter;

  @override
  void initState() {
    super.initState();

    _player = AudioPlayer();

    _controllerCallback = () => _togglePlayback(force: true);
    _playAndWaitCallback = _playAndWaitForCompletion;

    widget.controller?.attach(
      _controllerCallback,
      playAndWait: _playAndWaitCallback,
      stop: _stop,
    );

    _player.onPlayerStateChanged.listen((state) {
      widget.onPlayingChanged?.call(state == PlayerState.playing);
      if (mounted) {
        setState(() {
          _playerState = state;
        });
      }
    });

    _player.onPlayerComplete.listen((_) {
      final completer = _playbackCompleter;

      if (completer != null && !completer.isCompleted) {
        completer.complete();
      }
      widget.onCompleted?.call();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final audioPath = _resolveAudioPath();

    if (_currentAudioPath != null && _currentAudioPath != audioPath) {
      unawaited(_stop());
    }

    _currentAudioPath = audioPath;
  }

  @override
  void didUpdateWidget(covariant TaskAudioWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(_controllerCallback);

      widget.controller?.attach(
        _controllerCallback,
        playAndWait: _playAndWaitCallback,
        stop: _stop,
      );
    }

    final oldPath = _resolveAudioPathFor(oldWidget.content);
    final newPath = _resolveAudioPath();

    if (oldPath != newPath) {
      unawaited(_stop());
    }

    _currentAudioPath = newPath;

    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        unawaited(_play());
      } else if (widget.stopOnDeactivate) {
        unawaited(_stop());
      }
    }
  }

  @override
  void dispose() {
    final completer = _playbackCompleter;

    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }

    widget.controller?.detach(_controllerCallback);
    unawaited(_player.dispose());
    super.dispose();
  }

  Future<void> _togglePlayback({bool force = false}) async {
    if (!widget.interactive && !force) {
      return;
    }

    final audioPath = _resolveAudioPath();

    if (audioPath == null || audioPath.trim().isEmpty) {
      return;
    }

    _currentAudioPath = audioPath;

    switch (_playerState) {
      case PlayerState.playing:
      case PlayerState.paused:
        await _player.stop();
        break;

      case PlayerState.stopped:
      case PlayerState.completed:
        await _player.play(AssetSource(_assetPath(audioPath)));
        break;

      case PlayerState.disposed:
        return;
    }
  }

  Future<void> _play() async {
    final audioPath = _resolveAudioPath();

    if (audioPath == null || audioPath.trim().isEmpty) {
      return;
    }

    _currentAudioPath = audioPath;

    await _player.play(AssetSource(_assetPath(audioPath)));
  }

  Future<void> _stop() async {
    await _player.stop();

    if (!mounted) return;

    setState(() {
      _playerState = PlayerState.stopped;
    });
  }

  String? _resolveAudioPath() {
    return _resolveAudioPathFor(widget.content);
  }

  String? _resolveAudioPathFor(AudioContent content) {
    final fixedPath = content.audioPath;

    if (fixedPath != null) {
      return fixedPath;
    }

    final localizedPaths = content.localizedPaths;

    if (localizedPaths == null) {
      return null;
    }

    final languageCode = Localizations.localeOf(context).languageCode;

    return localizedPaths[languageCode] ?? localizedPaths['uk'];
  }

  String _assetPath(String path) {
    const prefix = 'assets/';

    if (path.startsWith(prefix)) {
      return path.substring(prefix.length);
    }

    return path;
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = _playerState == PlayerState.playing;

    if (widget.child != null) {
      final child = widget.child!;

      // Зовнішній віджет керує натисканням.
      if (!widget.interactive) {
        return child;
      }
      if (!widget.highlight) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _togglePlayback(),
          child: child,
        );
      }

      final colorScheme = Theme.of(context).colorScheme;

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _togglePlayback(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isPlaying ? colorScheme.primaryContainer : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: child,
        ),
      );
    }

    if (!widget.showIcon) {
      return const SizedBox.shrink();
    }

    final iconColor =
        widget.iconColor ?? Theme.of(context).colorScheme.onSurface;

    final size = widget.size;

    final icon = Icon(
      isPlaying ? widget.stopIcon : widget.playIcon,
      color: iconColor,
      size: size == null ? 32 : size * 0.6,
    );

    if (!widget.interactive) {
      return icon;
    }
    final cube = Theme.of(context).extension<CubeStyle>();

    if (cube != null) {
      return _buildCubeButton(cube, isPlaying);
    }
    return IconButton.filled(
      onPressed: _resolveAudioPath() == null ? null : () => _togglePlayback(),
      icon: icon,
      tooltip: isPlaying ? context.l10n.stop : context.l10n.play,
      style: size == null
          ? null
          : IconButton.styleFrom(
              fixedSize: Size.square(size),
              minimumSize: Size.square(size),
              padding: EdgeInsets.zero,
              // Без цього Android додає поле до 48 px.
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.standard,
            ),
    );
  }

  Future<void> _playAndWaitForCompletion() async {
    final audioPath = _resolveAudioPath();

    if (!mounted || audioPath == null || audioPath.trim().isEmpty) {
      return;
    }

    final completer = Completer<void>();
    _playbackCompleter = completer;

    try {
      if (_playerState == PlayerState.playing ||
          _playerState == PlayerState.paused) {
        await _player.stop();
      }

      if (!mounted) return;

      _currentAudioPath = audioPath;

      await _player.play(AssetSource(_assetPath(audioPath)));

      // Очікуємо завершення самого аудіо.
      await completer.future;
    } catch (error) {
      // Помилка аудіо не повинна блокувати завершення завдання.
    } finally {
      if (!completer.isCompleted) {
        completer.complete();
      }

      if (identical(_playbackCompleter, completer)) {
        _playbackCompleter = null;
      }
    }
  }

  /// Кнопка відтворення у вигляді кубика.
  Widget _buildCubeButton(CubeStyle cube, bool isPlaying) {
    final colors = isPlaying ? cube.audioPlaying : cube.audio;
    final enabled = _resolveAudioPath() != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Заданий розмір, інакше заповнюємо квадрат або беремо стандартний.
        final side =
            widget.size ??
            (constraints.isTight ? constraints.biggest.shortestSide : 72.0);

        return Semantics(
          button: true,
          enabled: enabled,
          label: isPlaying ? context.l10n.stop : context.l10n.play,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => _togglePlayback() : null,
            child: Opacity(
              opacity: enabled ? 1 : 0.4,
              child: SizedBox.square(
                dimension: side,
                child: CubeTile(
                  style: cube,
                  colors: colors,
                  size: side,
                  pressed: isPlaying,
                  child: Icon(
                    isPlaying ? widget.stopIcon : widget.playIcon,
                    color: widget.iconColor ?? colors.content,
                    size: side * 0.6,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
