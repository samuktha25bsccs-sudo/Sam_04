import 'package:material_ui/material_ui.dart';

import '../models/routine_activity.dart';
import '../models/routine_period.dart';
import '../providers/routine_session.dart';
import 'routine_steps_dialog.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({
    super.key,
    required this.session,
    this.selectedPeriod = RoutinePeriod.morning,
    this.onPeriodChanged,
  });

  final RoutineSession session;
  final RoutinePeriod selectedPeriod;
  final ValueChanged<RoutinePeriod>? onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = session.totalCount == 0
        ? 0.0
        : session.completedCount / session.totalCount;

    return Scaffold(
      appBar: AppBar(title: const Text("Today's schedule")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        children: [
          Text(
            'Daily routine',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Picture cards show what comes next. Tap a card when you finish a step.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final period in RoutinePeriod.values)
                ChoiceChip(
                  key: ValueKey('routine-period-${period.name}'),
                  label: Text(period.label),
                  selected: period == selectedPeriod,
                  onSelected: onPeriodChanged == null
                      ? null
                      : (_) => onPeriodChanged!(period),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${session.completedCount} of ${session.totalCount} steps',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                    semanticsLabel: 'Routine progress',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (var index = 0; index < session.activities.length; index++) ...[
            _ActivityCard(
              activity: session.activities[index],
              stepNumber: index + 1,
              completed: session.isCompleted(session.activities[index].id),
              onChanged: () =>
                  session.toggleActivity(session.activities[index].id),
              onOpenSteps: () => showDialog<void>(
                context: context,
                builder: (context) => RoutineStepsDialog(
                  activity: session.activities[index],
                  completed: session.isCompleted(session.activities[index].id),
                  onComplete: () =>
                      session.toggleActivity(session.activities[index].id),
                ),
              ),
            ),
            if (index != session.activities.length - 1)
              const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.stepNumber,
    required this.completed,
    required this.onChanged,
    required this.onOpenSteps,
  });

  final RoutineActivity activity;
  final int stepNumber;
  final bool completed;
  final VoidCallback onChanged;
  final VoidCallback onOpenSteps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pictureSize = MediaQuery.sizeOf(context).width < 380 ? 72.0 : 88.0;
    final pictureColors = [
      colors.primaryContainer,
      colors.secondaryContainer,
      colors.tertiaryContainer,
      colors.surfaceContainerHigh,
    ];

    return Card(
      color: completed ? colors.secondaryContainer : colors.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onOpenSteps,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                key: ValueKey('activity-picture-${activity.id}'),
                width: pictureSize,
                height: pictureSize,
                decoration: BoxDecoration(
                  color: pictureColors[(stepNumber - 1) % pictureColors.length],
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Semantics(
                  image: true,
                  label: '${activity.title} picture',
                  child: Text(
                    activity.picture,
                    style: TextStyle(fontSize: pictureSize * 0.54),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Step $stepNumber',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${activity.durationMinutes} minutes',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Checkbox(
                key: ValueKey('activity-${activity.id}'),
                value: completed,
                onChanged: (_) => onChanged(),
                semanticLabel:
                    'Mark ${activity.title} as ${completed ? 'not done' : 'done'}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
