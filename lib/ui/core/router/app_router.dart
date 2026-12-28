import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/strata_module.dart';
import '../../features/app_state/app_view_model.dart';
import '../../features/dashboard/views/today_screen.dart';
import '../../features/focus/views/focus_placeholder_screen.dart';
import '../../features/health/views/health_placeholder_screen.dart';
import '../../features/money/views/money_placeholder_screen.dart';
import '../../features/onboarding/views/onboarding_screen.dart';
import '../../features/people/views/people_placeholder_screen.dart';
import '../../features/settings/views/settings_screen.dart';
import '../../features/settings/views/theme_studio_screen.dart';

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

      // Guard against staying on a module route that was just toggled off.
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
            pageBuilder: (context, state) => NoTransitionPage(
              child: TodayScreen(viewModel: appViewModel),
            ),
          ),
          GoRoute(
            path: '/focus',
            pageBuilder: (context, state) => NoTransitionPage(
              child: FocusPlaceholderScreen(viewModel: appViewModel),
            ),
          ),
          GoRoute(
            path: '/health',
            pageBuilder: (context, state) => NoTransitionPage(
              child: HealthPlaceholderScreen(viewModel: appViewModel),
            ),
          ),
          GoRoute(
            path: '/money',
            pageBuilder: (context, state) => NoTransitionPage(
              child: MoneyPlaceholderScreen(viewModel: appViewModel),
            ),
          ),
          GoRoute(
            path: '/people',
            pageBuilder: (context, state) => NoTransitionPage(
              child: PeoplePlaceholderScreen(viewModel: appViewModel),
            ),
          ),
        ],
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
    final scheme = Theme.of(context).colorScheme;

    // Flutter's NavigationBar requires at least 2 destinations.
    // When all optional modules are hidden, keep Today distraction-free
    // with no bottom navigation bar.
    if (enabledModules.isEmpty) {
      return Scaffold(body: child);
    }

    final paths = <String>['/today', ...enabledModules.map((m) => m.routePath)];
    final currentIndex = paths.indexOf(location);
    final selectedIndex = currentIndex >= 0 ? currentIndex : 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: scheme.outline, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            final target = paths[index];
            if (target != location) {
              context.go(target);
            }
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.wb_sunny_outlined),
              selectedIcon: Icon(Icons.wb_sunny_rounded),
              label: 'Today',
            ),
            for (final module in enabledModules)
              NavigationDestination(
                icon: Icon(module.icon),
                selectedIcon: Icon(module.selectedIcon),
                label: module.shortLabel,
              ),
          ],
        ),
      ),
    );
  }
}
