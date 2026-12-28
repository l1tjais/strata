import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/strata_module.dart';
import '../../features/app_state/app_view_model.dart';
import '../../features/body/views/body_screen.dart';
import '../../features/dashboard/views/today_screen.dart';
import '../../features/memory/views/memory_screen.dart';
import '../../features/mind/views/mind_screen.dart';
import '../../features/money/views/money_screen.dart';
import '../../features/onboarding/views/onboarding_screen.dart';
import '../../features/relationships/views/relationships_screen.dart';
import '../../features/settings/views/scratchpad_screen.dart';
import '../../features/settings/views/settings_screen.dart';
import '../../features/settings/views/theme_studio_screen.dart';
import '../widgets/quick_capture_sheet.dart';
import '../widgets/strata_center_dock.dart';

CustomTransitionPage<void> _strataTabPage(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 190),
    reverseTransitionDuration: const Duration(milliseconds: 160),
    child: child,
    transitionsBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.015),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

GoRouter createAppRouter(AppViewModel appViewModel) {
  return GoRouter(
    initialLocation: appViewModel.settings.hasCompletedOnboarding
        ? '/today'
        : '/onboarding',
    refreshListenable: appViewModel,
    redirect: (context, state) {
      final onboarded = appViewModel.settings.hasCompletedOnboarding;
      final location = state.matchedLocation;

      if (!onboarded && location != '/onboarding') {
        return '/onboarding';
      }
      if (onboarded && location == '/onboarding') {
        return '/today';
      }

      for (final module in StrataModule.values) {
        if (location == module.routePath &&
            !appViewModel.settings.enabledModules.contains(module)) {
          return '/today';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingScreen(viewModel: appViewModel),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShellScaffold(
          viewModel: appViewModel,
          location: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/today',
            pageBuilder: (context, state) => _strataTabPage(
              state,
              TodayScreen(viewModel: appViewModel),
            ),
          ),
          GoRoute(
            path: '/mind',
            pageBuilder: (context, state) => _strataTabPage(
              state,
              MindScreen(viewModel: appViewModel),
            ),
          ),
          GoRoute(
            path: '/body',
            pageBuilder: (context, state) => _strataTabPage(
              state,
              BodyScreen(viewModel: appViewModel),
            ),
          ),
          GoRoute(
            path: '/money',
            pageBuilder: (context, state) => _strataTabPage(
              state,
              MoneyScreen(viewModel: appViewModel),
            ),
          ),
          GoRoute(
            path: '/relationships',
            pageBuilder: (context, state) => _strataTabPage(
              state,
              RelationshipsScreen(viewModel: appViewModel),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/memory',
        builder: (context, state) => MemoryScreen(viewModel: appViewModel),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => SettingsScreen(viewModel: appViewModel),
        routes: [
          GoRoute(
            path: 'themes',
            builder: (context, state) =>
                ThemeStudioScreen(viewModel: appViewModel),
          ),
          GoRoute(
            path: 'scratchpad',
            builder: (context, state) =>
                ScratchpadScreen(viewModel: appViewModel),
          ),
        ],
      ),
    ],
  );
}

class MainShellScaffold extends StatelessWidget {
  const MainShellScaffold({
    super.key,
    required this.viewModel,
    required this.location,
    required this.child,
  });

  final AppViewModel viewModel;
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final enabledModules = viewModel.settings.orderedEnabledModules;

    return Scaffold(
      body: child,
      bottomNavigationBar: StrataCenterDock(
        enabledModules: enabledModules,
        currentLocation: location,
        onSelectRoute: (route) {
          if (route != location) {
            context.go(route);
          }
        },
        onQuickCapture: () => showQuickCaptureSheet(context, viewModel),
      ),
    );
  }
}
