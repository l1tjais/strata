import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_ring_gauge.dart';
import '../../app_state/app_view_model.dart';

Future<void> showFocusSessionSheet(
  BuildContext context,
  AppViewModel viewModel, {
  int initialMinutes = 25,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) => _FocusSessionScreen(
      viewModel: viewModel,
      initialMinutes: initialMinutes,
    ),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}

class _FocusSessionScreen extends StatefulWidget {
  const _FocusSessionScreen({
    required this.viewModel,
    required this.initialMinutes,
  });

  final AppViewModel viewModel;
  final int initialMinutes;

  @override
  State<_FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends State<_FocusSessionScreen> {
  final TextEditingController _labelController =
      TextEditingController(text: 'Deep focus');
  late int _selectedMinutes;
  late int _secondsRemaining;
  bool _running = false;
  bool _completed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _selectedMinutes = widget.initialMinutes;
    _secondsRemaining = _selectedMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _labelController.dispose();
    super.dispose();
  }

  void _setDuration(int minutes) {
    if (_running) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedMinutes = minutes;
      _secondsRemaining = minutes * 60;
      _completed = false;
    });
  }

  void _toggleTimer() {
    HapticFeedback.mediumImpact();
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining <= 1) {
        timer.cancel();
        _finishSession(loggedMinutes: _selectedMinutes);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  Future<void> _finishSession({required int loggedMinutes}) async {
    _timer?.cancel();
    HapticFeedback.heavyImpact();
    await widget.viewModel.logFocusSession(
      label: _labelController.text,
      durationMinutes: loggedMinutes,
    );
    if (!mounted) return;
    setState(() {
      _running = false;
      _completed = true;
      _secondsRemaining = 0;
    });
  }

  String _formatClock(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    final totalSeconds = _selectedMinutes * 60;
    final elapsedSeconds = totalSeconds - _secondsRemaining;
    final progress = totalSeconds > 0 ? elapsedSeconds / totalSeconds : 0.0;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  const ShadBadge.secondary(child: Text('Focus session')),
                  const Spacer(),
                  ShadButton.ghost(
                    size: ShadButtonSize.sm,
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ShadInput(
                controller: _labelController,
                enabled: !_running && !_completed,
                textAlign: TextAlign.center,
                placeholder: const Text('What are you focusing on?'),
              ),
              const Spacer(),
              StrataRingGauge(
                progress: _completed ? 1.0 : progress,
                color: _completed ? palette.body : cs.primary,
                trackColor: cs.muted,
                size: 204,
                strokeWidth: 10,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _completed ? 'Done' : _formatClock(_secondsRemaining),
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 40,
                        color: _completed ? palette.body : cs.foreground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _completed
                          ? '$_selectedMinutes min saved'
                          : (_running ? 'Stay present' : 'Ready when you are'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              if (!_running && !_completed)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final mins in const [15, 25, 45, 60])
                      _selectedMinutes == mins
                          ? ShadButton(
                              size: ShadButtonSize.sm,
                              onPressed: () => _setDuration(mins),
                              child: Text('${mins}m'),
                            )
                          : ShadButton.outline(
                              size: ShadButtonSize.sm,
                              onPressed: () => _setDuration(mins),
                              child: Text('${mins}m'),
                            ),
                  ],
                ),
              const Spacer(),
              if (_completed)
                ShadButton(
                  width: double.infinity,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Mind'),
                )
              else
                Column(
                  children: [
                    ShadButton(
                      width: double.infinity,
                      onPressed: _toggleTimer,
                      child: Text(_running ? 'Pause' : 'Start Focus'),
                    ),
                    if (_running || elapsedSeconds >= 60) ...[
                      const SizedBox(height: 8),
                      ShadButton.ghost(
                        onPressed: () => _finishSession(
                          loggedMinutes: (elapsedSeconds / 60)
                              .ceil()
                              .clamp(1, _selectedMinutes),
                        ),
                        child: const Text('Finish & save elapsed time'),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
