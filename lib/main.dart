import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Не блокуємо запуск: помилка або відсутність API не повинні
  // зупиняти застосунок. Для вебу фокусу немає.
  if (!kIsWeb) {
    unawaited(
      AudioPlayer.global
          .setAudioContext(
            AudioContextConfig(
              focus: AudioContextConfigFocus.mixWithOthers,
            ).build(),
          )
          .catchError((Object _) {}),
    );
  }

  runApp(const ProviderScope(child: MyApp()));
}
