import 'package:material_ui/material_ui.dart';

import '../providers/routine_session.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.session,
    required this.onNavigate,
  });

  final RoutineSession session;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
        children: [
          Text(
            'AutiRoutine',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 24),
          Text(
            'A calmer day starts here',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'One step at a time. Your routine is ready when you are.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Card(
            color: isDark ? colors.primaryContainer : AppTheme.mintSurface,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.wb_sunny_outlined,
                      color: Color(0xFF397E73),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Your day, made simple',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? colors.onPrimaryContainer
                          : const Color(0xFF283832),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'See each activity in order and take a break whenever you need one.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: isDark
                          ? colors.onPrimaryContainer
                          : const Color(0xFF45574F),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => onNavigate(1),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text("Open today's schedule"),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Today so far',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${session.completedCount} of ${session.totalCount} activities done',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: session.completedCount / session.totalCount,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    semanticsLabel: 'Activities completed today',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Helpful tools',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          _QuickLink(
            icon: Icons.emoji_events_outlined,
            title: 'Celebrate your progress',
            subtitle: 'See the steps you have completed',
            onTap: () => onNavigate(2),
          ),
          const SizedBox(height: 12),
          _QuickLink(
            icon: Icons.forum_outlined,
            title: 'Share what you need',
            subtitle: 'Choose a picture to communicate',
            onTap: () => onNavigate(3),
          ),
        ],
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
          child: Icon(icon),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
