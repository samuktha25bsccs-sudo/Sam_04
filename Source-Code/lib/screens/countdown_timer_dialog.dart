import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/routine_activity.dart';

class CountdownTimerDialog extends StatefulWidget {
  const CountdownTimerDialog({super.key, required this.activity});

  final RoutineActivity activity;

  @override
  State<CountdownTimerDialog> createState() => _CountdownTimerDialogState();
}

class _CountdownTimerDialogState extends State<CountdownTimerDialog> {
  late final int _totalSeconds;
  late int _remainingSeconds;
  Timer? _ticker;
  bool _isRunning = false;
  bool _isFinished = false;
  bool _soundEnabled = false;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.activity.durationMinutes * 60;
    _remainingSeconds = _totalSeconds;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = _remainingSeconds / _totalSeconds;

    return AlertDialog(
      title: Text(widget.activity.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: progress),
                    duration: const Duration(milliseconds: 900),
                    builder: (context, animatedProgress, _) =>
                        CircularProgressIndicator(
                          value: animatedProgress,
                          strokeWidth: 12,
                          backgroundColor: colors.surfaceContainerHighest,
                          semanticsLabel: 'Countdown timer progress',
                        ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(_remainingSeconds),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isFinished
                            ? 'Time is up'
                            : _isRunning
                            ? 'Time remaining'
                            : 'Ready when you are',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Gentle sound when finished'),
              value: _soundEnabled,
              onChanged: (enabled) => setState(() => _soundEnabled = enabled),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        TextButton(onPressed: _reset, child: const Text('Reset')),
        FilledButton(
          onPressed: _isRunning
              ? _pause
              : _isFinished
              ? _startAgain
              : _start,
          child: Text(
            _isRunning
                ? 'Pause'
                : _isFinished
                ? 'Start again'
                : 'Start timer',
          ),
        ),
      ],
    );
  }

  void _start() {
    _ticker = Timer.periodic(const Duration(seconds: 1), _update);
    setState(() => _isRunning = true);
  }

  void _pause() {
    _ticker?.cancel();
    _ticker = null;
    setState(() => _isRunning = false);
  }

  void _startAgain() {
    _reset();
    _start();
  }

  void _reset() {
    _ticker?.cancel();
    _ticker = null;
    setState(() {
      _remainingSeconds = _totalSeconds;
      _isRunning = false;
      _isFinished = false;
    });
  }

  void _update(Timer timer) {
    if (_remainingSeconds <= 1) {
      timer.cancel();
      _ticker = null;
      setState(() {
        _remainingSeconds = 0;
        _isRunning = false;
        _isFinished = true;
      });
      if (_soundEnabled) {
        unawaited(_playCompletionSound());
      }
      return;
    }

    setState(() => _remainingSeconds--);
  }

  Future<void> _playCompletionSound() async {
    try {
      await SystemSound.play(SystemSoundType.alert);
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              'The timer sound is unavailable: ${error.message ?? 'platform error.'}',
            ),
          ),
        );
      }
    } on MissingPluginException {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('The timer sound is unavailable on this platform.'),
          ),
        );
      }
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
