import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'ui/core/router/app_router.dart';
import 'ui/features/app_state/app_view_model.dart';

class StrataApp extends StatefulWidget {
  const StrataApp({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<StrataApp> createState() => _StrataAppState();
}

class _StrataAppState extends State<StrataApp> with WidgetsBindingObserver {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = createAppRouter(widget.viewModel);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh real Android screen-time stats whenever returning from Settings.
      widget.viewModel.refreshScreenTime();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final shadTheme = widget.viewModel.resolvedShadThemeData;
        final isDark = widget.viewModel.activeTheme.isDark;
        return ShadApp.custom(
          theme: shadTheme,
          darkTheme: shadTheme,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          appBuilder: (context) {
            return MaterialApp.router(
              title: 'Strata',
              debugShowCheckedModeBanner: false,
              theme: widget.viewModel.resolvedThemeData,
              themeAnimationDuration: const Duration(milliseconds: 220),
              localizationsDelegates: const [
                GlobalShadLocalizations.delegate,
              ],
              routerConfig: _router,
            );
          },
        );
      },
    );
  }
}
