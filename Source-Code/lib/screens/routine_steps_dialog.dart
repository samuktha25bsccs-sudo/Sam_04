import 'package:material_ui/material_ui.dart';

import '../models/routine_activity.dart';
import 'countdown_timer_dialog.dart';

class RoutineStepsDialog extends StatefulWidget {
  const RoutineStepsDialog({
    super.key,
    required this.activity,
    required this.completed,
    required this.onComplete,
  });

  final RoutineActivity activity;
  final bool completed;
  final VoidCallback onComplete;

  @override
  State<RoutineStepsDialog> createState() => _RoutineStepsDialogState();
}

class _RoutineStepsDialogState extends State<RoutineStepsDialog> {
  int _stepIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final steps = widget.activity.steps;
    final step = steps.isEmpty ? null : steps[_stepIndex];

    return AlertDialog(
      title: Text(widget.activity.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 420),
        child: SingleChildScrollView(
          child: step == null
              ? Text(
                  'This activity does not have picture instructions yet. '
                  'A grown-up can add simple steps in the routine builder.',
                  style: theme.textTheme.bodyLarge,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Step ${_stepIndex + 1} of ${steps.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (_stepIndex + 1) / steps.length,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      semanticsLabel: 'Activity step progress',
                    ),
                    const SizedBox(height: 20),
                    Container(
                      constraints: const BoxConstraints(
                        minHeight: 160,
                        maxHeight: 240,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: Semantics(
                        image: true,
                        label: '${step.instruction} picture',
                        child: Text(
                          step.picture,
                          style: const TextStyle(fontSize: 88),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      step.instruction,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (context) =>
                            CountdownTimerDialog(activity: widget.activity),
                      ),
                      icon: const Icon(Icons.timer_outlined),
                      label: const Text('Start activity timer'),
                    ),
                  ],
                ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        if (step != null) ...[
          if (_stepIndex > 0)
            TextButton(
              onPressed: () => setState(() => _stepIndex--),
              child: const Text('Back'),
            ),
          FilledButton(
            onPressed: () {
              if (_stepIndex < steps.length - 1) {
                setState(() => _stepIndex++);
                return;
              }
              if (!widget.completed) {
                widget.onComplete();
              }
              Navigator.of(context).pop();
            },
            child: Text(
              _stepIndex < steps.length - 1
                  ? 'Next step'
                  : widget.completed
                  ? 'Done'
                  : 'Mark activity done',
            ),
          ),
        ],
      ],
    );
  }
}
