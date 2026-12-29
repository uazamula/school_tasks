import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/extensions/context_extension.dart';
import '../core/navigation/main_shell.dart';
import '../features/home/pages/home_page.dart';
import '../features/learning/presentation/dialogs/kids_exit_dialog.dart';
import '../features/learning/presentation/pages/learning_page.dart';
import '../features/profile/pages/profile_page.dart';
import '../features/settings/pages/settings_page.dart';
import 'app_routes.dart';
import 'settings_access_guard.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final homeBranchNavigatorKey = GlobalKey<NavigatorState>();
final settingsBranchNavigatorKey = GlobalKey<NavigatorState>();
final profileBranchNavigatorKey = GlobalKey<NavigatorState>();

final LearningExitGuard _learningExitGuard = LearningExitGuard();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.home,
  refreshListenable: settingsAccessGuard,
  redirect: (context, state) {
    final guard = settingsAccessGuard;

    // Будь-який інший маршрут скидає дозвіл: наступний вхід знову з перевіркою.
    if (state.matchedLocation != AppRoutes.settings) {
      guard.unlocked = false;
      return null;
    }

    // У дитячому режимі налаштування лише після батьківського контролю.
    if (guard.kidsUi && !guard.unlocked) {
      return AppRoutes.home;
    }

    return null;
  },
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: homeBranchNavigatorKey,
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: profileBranchNavigatorKey,
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: settingsBranchNavigatorKey,
          routes: [
            GoRoute(
              path: AppRoutes.settings,
              builder: (context, state) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/learning/:topicId',
      parentNavigatorKey: rootNavigatorKey,
      onExit: (context, state) async {
        if (_learningExitGuard.allowExit) {
          _learningExitGuard.allowExit = false;
          return true;
        }

        final guard = _learningExitGuard;

        // Дитячий режим: один діалог з двома піктограмами.
        if (guard.isKidsUi) {
          guard.onExitDialogOpened?.call();

          final shouldExit = await showKidsExitDialog(
            context,
            losesProgress: guard.losesOnExit?.call() ?? true,
          );

          if (!shouldExit) {
            guard.onExitDialogClosed?.call();
            return false;
          }

          // Серія зі складеними парами: зберігаємо автоматично,
          // сторінка сама піде на головну без оверлею.
          if (guard.hasSavableProgress?.call() ?? false) {
            guard.finishOnQuit?.call();
            return false;
          }

          guard.allowExit = true;

          Future.microtask(() {
            if (!context.mounted) {
              return;
            }

            Router.neglect(context, () => context.go(AppRoutes.home));
          });

          return false;
        }

        if (guard.hasSavableProgress?.call() ?? false) {
          guard.onExitDialogOpened?.call();

          final shouldFinish = await _confirmLearningFinish(
            context,
            guard.exitSummary?.call(),
            guard.exitNote?.call(),
          );

          if (!shouldFinish) {
            guard.onExitDialogClosed?.call();
            return false;
          }

          // Сторінка сама збереже результат і перейде на головну.
          guard.finishOnQuit?.call();
          return false;
        }
        guard.onExitDialogOpened?.call();

        final shouldExit = await _confirmLearningExit(
          context,
          guard.exitNote?.call(),
        );

        if (!shouldExit) {
          guard.onExitDialogClosed?.call();
          return false;
        }
        // Не дозволяємо поточному Back завершити маршрут.
        // Замість цього нижче виконаємо такий самий перехід,
        // як при нормальному завершенні теми.
        _learningExitGuard.allowExit = true;

        Future.microtask(() {
          if (!context.mounted) {
            return;
          }

          Router.neglect(context, () => context.go(AppRoutes.home));
        });

        return false;
      },
      pageBuilder: (context, state) {
        final topicId = state.pathParameters['topicId']!;

        return NoTransitionPage(
          key: state.pageKey,
          child: LearningPage(topicId: topicId, exitGuard: _learningExitGuard),
        );
      },
    ),
  ],
);

Future<bool> _confirmLearningFinish(
  BuildContext context,
  String? summary,
  String? note,
) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        title: Text(context.l10n.finishAndSaveTitle),
        content: Text([?summary, ?note].join('\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.continueAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.finish),
          ),
        ],
      );
    },
  );

  return result == true;
}

Future<bool> _confirmLearningExit(BuildContext context, String? note) async {
  final shouldExit = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        title: Text(context.l10n.exitTitle),
        content: Text(note ?? context.l10n.resultWillBeLost),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(false);
            },
            child: Text(context.l10n.stay),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop(true);
            },
            child: Text(context.l10n.exitAction),
          ),
        ],
      );
    },
  );

  return shouldExit == true;
}

class LearningExitGuard {
  bool allowExit = false;

  /// Дитячий режим: реєструє LearningPage.
  bool isKidsUi = false;

  /// Нижче поля реєструє LearningPage, поки вона відкрита.
  bool Function()? hasSavableProgress;
  String? Function()? exitSummary;
  VoidCallback? onExitDialogOpened;
  VoidCallback? onExitDialogClosed;
  VoidCallback? finishOnQuit;

  /// Що станеться з результатом при виході.
  String Function()? exitNote;

  /// Чи пропаде щось при виході.
  bool Function()? losesOnExit;

  void detach() {
    hasSavableProgress = null;
    exitSummary = null;
    onExitDialogOpened = null;
    onExitDialogClosed = null;
    finishOnQuit = null;
    isKidsUi = false;
    exitNote = null;
    losesOnExit = null;
  }
}
