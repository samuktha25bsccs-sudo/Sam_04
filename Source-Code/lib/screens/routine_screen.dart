import 'package:material_ui/material_ui.dart';

import '../models/routine_activity.dart';
import '../providers/routine_session.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key, required this.session});

  final RoutineSession session;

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
            'Morning routine',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Take each step at your own pace. You can change a step any time.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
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
  });

  final RoutineActivity activity;
  final int stepNumber;
  final bool completed;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Text(activity.picture, style: const TextStyle(fontSize: 24)),
        ),
        title: Text(
          '$stepNumber. ${activity.title}',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text('${activity.durationMinutes} min'),
        trailing: Checkbox(
          key: ValueKey('activity-${activity.id}'),
          value: completed,
          onChanged: (_) => onChanged(),
          semanticLabel:
              'Mark ${activity.title} as ${completed ? 'not done' : 'done'}',
        ),
        onTap: onChanged,
      ),
    );
  }
}
