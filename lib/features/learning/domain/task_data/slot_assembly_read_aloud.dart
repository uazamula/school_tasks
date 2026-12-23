import '../tasks/content/audio_content.dart';

/// Озвучення після складання: склади по черзі, потім усе слово.
class SlotAssemblyReadAloud {
  const SlotAssemblyReadAloud({this.wordAudio});

  /// Аудіо всього слова. null: слово лише підсвічується.
  final AudioContent? wordAudio;
}
