import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/core/router/app_router.dart';
import 'ui/features/app_state/app_view_model.dart';

class StrataApp extends StatefulWidget {
  const StrataApp({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<StrataApp> createState() => _StrataAppState();
}

class _StrataAppState extends State<StrataApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(widget.viewModel);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final themeData = widget.viewModel.activeTheme.toThemeData();
        return MaterialApp.router(
          title: 'Strata',
          debugShowCheckedModeBanner: false,
          theme: themeData,
          themeAnimationDuration: const Duration(milliseconds: 220),
          routerConfig: _router,
        );
      },
    );
  }
}
