import '../domain/tasks/content/task_content.dart';

/// Зображення з assets/images. Без розширення вважається png.
ImageContent img(String name) =>
    ImageContent('assets/images/${name.contains('.') ? name : '$name.png'}');
