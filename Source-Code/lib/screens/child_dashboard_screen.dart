import 'package:material_ui/material_ui.dart';

import '../models/child_profile.dart';
import '../providers/routine_session.dart';
import '../theme/app_theme.dart';

class ChildDashboardScreen extends StatelessWidget {
  const ChildDashboardScreen({
    super.key,
    required this.profile,
    required this.session,
    required this.onNavigate,
    required this.onParentView,
  });

  final ChildProfile profile;
  final RoutineSession session;
  final ValueChanged<int> onNavigate;
  final VoidCallback onParentView;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final nextActivity = session.nextActivity;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'AutiRoutine',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onParentView,
                    icon: const Icon(Icons.family_restroom_rounded),
                    label: const Text('Grown-ups'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colors.secondaryContainer,
                    child: Text(
                      profile.avatar,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hi, ${profile.nickname}!',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'What would you like to do?',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                color: isDark ? colors.primaryContainer : AppTheme.mintSurface,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: nextActivity == null
                      ? Row(
                          children: [
                            const Text('🌟', style: TextStyle(fontSize: 44)),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'You finished all your steps!',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? colors.onPrimaryContainer
                                      : const Color(0xFF283832),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: Colors.white,
                              child: Text(
                                nextActivity.picture,
                                style: const TextStyle(fontSize: 36),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Your next picture',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: isDark
                                          ? colors.onPrimaryContainer
                                          : const Color(0xFF45574F),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    nextActivity.title,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? colors.onPrimaryContainer
                                          : const Color(0xFF283832),
                                    ),
                                  ),
                                  Text(
                                    '${nextActivity.durationMinutes} minutes',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: isDark
                                          ? colors.onPrimaryContainer
                                          : const Color(0xFF45574F),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                key: const ValueKey('child-open-routine'),
                onPressed: () => onNavigate(1),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(76),
                  textStyle: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                icon: const Icon(Icons.view_agenda_rounded, size: 32),
                label: const Text('My routine'),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                key: const ValueKey('child-open-communication'),
                onPressed: () => onNavigate(3),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(76),
                  textStyle: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 30),
                label: const Text('I need something'),
              ),
              const SizedBox(height: 18),
              Card(
                color: isDark
                    ? colors.tertiaryContainer
                    : AppTheme.peachSurface,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  leading: Icon(
                    Icons.star_rounded,
                    size: 36,
                    color: isDark
                        ? colors.onTertiaryContainer
                        : const Color(0xFFCC8A22),
                  ),
                  title: Text(
                    '${session.stars} ${session.stars == 1 ? 'star' : 'stars'} today',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? colors.onTertiaryContainer
                          : const Color(0xFF765322),
                    ),
                  ),
                  subtitle: Text(
                    'Every step counts',
                    style: TextStyle(
                      color: isDark
                          ? colors.onTertiaryContainer
                          : const Color(0xFF765322),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
