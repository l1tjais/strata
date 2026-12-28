import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/app_state/app_view_model.dart';
import '../theme/strata_themes.dart';

Future<void> showDistractionPauseDialog(
  BuildContext context,
  AppViewModel viewModel,
) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (context, _, _) => _DistractionPauseScreen(viewModel: viewModel),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}

class _DistractionPauseScreen extends StatefulWidget {
  const _DistractionPauseScreen({required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<_DistractionPauseScreen> createState() =>
      _DistractionPauseScreenState();
}

class _DistractionPauseScreenState extends State<_DistractionPauseScreen>
    with SingleTickerProviderStateMixin {
  int _secondsLeft = 5;
  Timer? _timer;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        HapticFeedback.lightImpact();
        setState(() => _secondsLeft = 0);
        timer.cancel();
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _logTrigger(String trigger) async {
    HapticFeedback.selectionClick();
    await widget.viewModel.addCustomMemory(
      dimension: 'Mind · Trigger',
      text: 'Paused before opening short-form video ($trigger).',
      confidence: 'Just logged',
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Trigger logged locally: $trigger')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ),
              const Spacer(),
              Text(
                'INTENTION PAUSE',
                style: theme.textTheme.labelSmall?.copyWith(color: palette.mind),
              ),
              const SizedBox(height: 12),
              Text(
                'One slow breath before opening Shorts',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 36),
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final scale = 0.92 + (_pulseController.value * 0.16);
                  return SizedBox(
                    width: 156,
                    height: 156,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 146,
                            height: 146,
                            decoration: BoxDecoration(
                              color: palette.mindSoft,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Container(
                          width: 98,
                          height: 98,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: palette.mind, width: 2),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _secondsLeft > 0 ? '$_secondsLeft' : '✓',
                                style: theme.textTheme.displaySmall?.copyWith(
                                  color: _secondsLeft > 0
                                      ? palette.textPrimary
                                      : palette.body,
                                ),
                              ),
                              if (_secondsLeft > 0)
                                Text('sec', style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              Text(
                'What pulled you here right now?',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final reason in const [
                    '5 min break',
                    'Stressed',
                    'Eating alone',
                  ])
                    ActionChip(
                      label: Text(reason),
                      onPressed: () => _logTrigger(reason),
                    ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: palette.mind),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Returned to your day')),
                    );
                  },
                  child: const Text('Return to my day'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
