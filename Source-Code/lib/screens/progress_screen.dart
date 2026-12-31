import 'package:material_ui/material_ui.dart';

import '../providers/routine_session.dart';
import '../theme/app_theme.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.session});

  final RoutineSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        children: [
          Text(
            'Every step counts',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your stars grow as you finish activities in today’s routine.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: isDark
                ? theme.colorScheme.tertiaryContainer
                : AppTheme.peachSurface,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFCC8A22),
                    size: 44,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${session.stars} stars today',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? theme.colorScheme.onTertiaryContainer
                                : const Color(0xFF765322),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${session.completedCount} of ${session.totalCount} activities completed',
                          style: TextStyle(
                            color: isDark
                                ? theme.colorScheme.onTertiaryContainer
                                : const Color(0xFF765322),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Today',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          for (final activity in session.activities)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Text(
                  activity.picture,
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(activity.title),
                trailing: Icon(
                  session.isCompleted(activity.id)
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: session.isCompleted(activity.id)
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                  semanticLabel: session.isCompleted(activity.id)
                      ? 'Completed'
                      : 'Not completed',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
