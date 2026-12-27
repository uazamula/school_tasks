import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extension.dart';
import '../../../core/navigation/kids_shell_bar.dart';
import '../../../core/preferences/preferences_provider.dart';
import '../../../core/ui/kids_ui_controller.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../routing/app_routes.dart';
import '../../learning/data/learning_content.dart';
import '../../learning/domain/topic/learning_node.dart';
import '../../learning/presentation/dialogs/topic_dialog.dart';
import '../../learning/presentation/widgets/tree/learning_node_widget.dart';
import '../../learning/providers/learning_results_controller.dart';
import '../../learning/providers/learning_tree_controller.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  Widget build(BuildContext context) {
    final topicResults = ref.watch(learningResultsControllerProvider);

    final treeState = ref.watch(learningTreeControllerProvider);
    final kidsUi = ref.watch(kidsUiControllerProvider).value ?? false;

    return AppScaffold(
      child: treeState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          return Center(child: Text(context.l10n.treeLoadError('$error')));
        },
        data: (_) {
          return ListView(
            children: [
              // Місце під кнопку, що лежить поверх (скролиться разом зі списком).
              if (kidsUi) const SizedBox(height: KidsShellBar.height),
              ...LearningContent.items.map((node) {
                return LearningNodeWidget(
                  node: node,
                  getTopicResult: (topicId) => topicResults[topicId],
                  onTopicPressed: _onTopicPressed,
                  isNodeExpanded: (nodeId) {
                    return ref
                        .read(learningTreeControllerProvider.notifier)
                        .isExpanded(nodeId);
                  },
                  onExpansionChanged: (nodeId) {
                    ref
                        .read(learningTreeControllerProvider.notifier)
                        .toggleNode(nodeId);
                  },
                  kidsMode: kidsUi,
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Future<void> _onTopicPressed(LearningNode topicNode) async {
    // Дитячий режим: тема стартує одразу, без діалогу.
    final kidsUi = ref.read(kidsUiControllerProvider).value ?? false;

    if (kidsUi) {
      await context.push(AppRoutes.learningFor(topicNode.id));
      return;
    }

    final topic = LearningContent.topics[topicNode.id]!;

    final topicResults = ref.read(learningResultsControllerProvider);

    final shouldStart = await showDialog<bool>(
      context: context,
      builder: (_) {
        return TopicDialog(
          topicNode: topicNode,
          topic: topic,
          result: topicResults[topicNode.id],
          onResetResult: () {
            _resetTopicResult(topicNode.id);
          },
        );
      },
    );

    if (shouldStart != true || !mounted) {
      return;
    }

    await context.push(AppRoutes.learningFor(topicNode.id));
  }

  Future<void> _resetTopicResult(String topicId) async {
    final preferences = await ref.read(appPreferencesProvider.future);

    await preferences.clearTopicResult(topicId);

    if (!mounted) {
      return;
    }

    ref.read(learningResultsControllerProvider.notifier).removeResult(topicId);
  }
}
