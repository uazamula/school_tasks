import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'features/learning/data/learning_content.dart';
import 'features/learning/domain/topic/topic_id_audit.dart';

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
  if (kDebugMode) unawaited(_reportUnknownTopicIds());
  runApp(const ProviderScope(child: MyApp()));
}

// новий метод
Future<void> _reportUnknownTopicIds() async {
  final preferences = await SharedPreferences.getInstance();
  final unknown = TopicIdAudit.unknownStoredIds(
    keys: preferences.getKeys(),
    knownIds: LearningContent.topics.keys.toSet(),
  );

  if (unknown.isNotEmpty) {
    debugPrint('Збережені дані без теми: ${unknown.join(', ')}');
  }
}
