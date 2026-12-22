import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../preferences/preferences_provider.dart';
import 'usage_statistics_controller.dart';
import 'usage_statistics_service.dart';
part 'usage_statistics_service_provider.g.dart';

@Riverpod(keepAlive: true)
Future<void> usageStatisticsService(Ref ref) async {
  final preferences = await ref.watch(appPreferencesProvider.future);

  final controller = ref.read(usageStatisticsControllerProvider.notifier);

  final service = UsageStatisticsService(
    preferences,
    onChanged: controller.update,
  );

  await service.initialize();

  ref.onDispose(service.dispose);
}
