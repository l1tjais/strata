import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../features/app_state/app_view_model.dart';
import '../theme/strata_themes.dart';
import 'strata_motion.dart';

Future<void> showDistractionPauseDialog(
  BuildContext context,
  AppViewModel viewModel,
) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 220),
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
    final cs = ShadTheme.of(context).colorScheme;
    final theme = Theme.of(context);
    final palette = context.strataPalette;

    return Scaffold(
      body: StrataDotGridBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ),
              const Spacer(),
              const ShadBadge.secondary(child: Text('Intention pause')),
              const SizedBox(height: 14),
              Text(
                'One slow breath before opening Shorts',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 36),
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final scale = 0.92 + (_pulseController.value * 0.14);
                  return SizedBox(
                    width: 152,
                    height: 152,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              color: cs.muted,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: cs.card,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _secondsLeft > 0 ? cs.foreground : palette.body,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _secondsLeft > 0 ? '$_secondsLeft' : '✓',
                                style: theme.textTheme.displaySmall?.copyWith(
                                  color: _secondsLeft > 0
                                      ? cs.foreground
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
                    ShadButton.outline(
                      size: ShadButtonSize.sm,
                      onPressed: () => _logTrigger(reason),
                      child: Text(reason),
                    ),
                ],
              ),
              const Spacer(),
              ShadButton(
                width: double.infinity,
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Returned to your day')),
                  );
                },
                child: const Text('Return to my day'),
              ),
              const SizedBox(height: 10),
              StrataHoldToConfirmButton(
                label: 'Hold to open Shorts anyway',
                icon: LucideIcons.timer,
                onConfirmed: () async {
                  await widget.viewModel.addCustomMemory(
                    dimension: 'Mind · Pause',
                    text: 'Proceeded mindfully after pause.',
                    confidence: 'Just logged',
                  );
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Proceeded mindfully after pause'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
