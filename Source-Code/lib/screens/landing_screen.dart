import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/routine_illustration.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  static const _features = [
    (
      '🧩',
      'Picture-led steps',
      'See one clear activity at a time with a familiar visual cue.',
    ),
    (
      '🌱',
      'Gentle progress',
      'Notice completed steps without pressure or a race against the clock.',
    ),
    (
      '💬',
      'Ways to communicate',
      'Choose a simple picture to show someone nearby what you need.',
    ),
  ];

  static const _audiences = [
    (
      Icons.child_care_rounded,
      'For children',
      'See what comes next, focus on one activity, and move at a comfortable pace.',
      AppTheme.mintSurface,
    ),
    (
      Icons.family_restroom_rounded,
      'For parents & caregivers',
      'Follow a clear sequence together and celebrate each completed step.',
      AppTheme.lavenderSurface,
    ),
    (
      Icons.school_rounded,
      'For teachers',
      'Use familiar visual prompts and simple request cards during the school day.',
      AppTheme.peachSurface,
    ),
  ];

  static const _routineSteps = [
    (
      Icons.view_agenda_rounded,
      'See the routine',
      'Activities are shown as picture-led steps in a predictable order.',
      AppTheme.mintSurface,
    ),
    (
      Icons.check_circle_outline_rounded,
      'Complete a step',
      'Mark activities as done and see the day’s progress take shape.',
      AppTheme.lavenderSurface,
    ),
    (
      Icons.emoji_events_outlined,
      'Celebrate and communicate',
      'Earn stars for completed activities or choose a card to express a need.',
      AppTheme.peachSurface,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.sunny,
                        color: theme.colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'AutiRoutine',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 640;
                      final copy = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A little more clarity,\none step at a time.',
                            style: theme.textTheme.displaySmall?.copyWith(
                              height: 1.12,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? theme.colorScheme.onPrimaryContainer
                                  : const Color(0xFF283832),
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 620),
                            child: Text(
                              'Picture cards turn a daily routine into small, clear steps. Children can see what comes next while caregivers and teachers support a predictable rhythm together.',
                              style: theme.textTheme.titleMedium?.copyWith(
                                height: 1.55,
                                color: isDark
                                    ? theme.colorScheme.onPrimaryContainer
                                    : const Color(0xFF45574F),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: onGetStarted,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Explore the routine'),
                          ),
                        ],
                      );

                      return Card(
                        color: isDark
                            ? theme.colorScheme.primaryContainer
                            : AppTheme.mintSurface,
                        child: Padding(
                          padding: EdgeInsets.all(isWide ? 32 : 24),
                          child: isWide
                              ? Row(
                                  children: [
                                    Expanded(child: copy),
                                    const SizedBox(width: 20),
                                    const RoutineIllustration(),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Align(
                                      alignment: Alignment.centerRight,
                                      child: RoutineIllustration(compact: true),
                                    ),
                                    const SizedBox(height: 12),
                                    copy,
                                  ],
                                ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Made for everyday moments',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = constraints.maxWidth >= 700
                          ? (constraints.maxWidth - 24) / 3
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final (picture, title, description) in _features)
                            SizedBox(
                              width: cardWidth,
                              child: Card(
                                color: isDark
                                    ? theme.colorScheme.surfaceContainerHigh
                                    : title == 'Gentle progress'
                                    ? AppTheme.lavenderSurface
                                    : title == 'Ways to communicate'
                                    ? AppTheme.peachSurface
                                    : Colors.white,
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        picture,
                                        style: const TextStyle(fontSize: 32),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        title,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: isDark
                                                  ? theme.colorScheme.onSurface
                                                  : const Color(0xFF34433D),
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        description,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              height: 1.4,
                                              color: isDark
                                                  ? theme
                                                        .colorScheme
                                                        .onSurfaceVariant
                                                  : const Color(0xFF58635D),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Made for the people around every child',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A shared visual routine can make everyday moments easier to understand and support.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildCards(context, _audiences, isDark: isDark),
                  const SizedBox(height: 32),
                  Text(
                    'How AutiRoutine works',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A simple loop: look ahead, take a step, and recognize progress.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildCards(context, _routineSteps, isDark: isDark),
                  const SizedBox(height: 28),
                  Card(
                    color: isDark
                        ? theme.colorScheme.primaryContainer
                        : AppTheme.mintSurface,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final textColor = isDark
                              ? theme.colorScheme.onPrimaryContainer
                              : const Color(0xFF283832);
                          final content = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ready for one small step?',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Explore the sample routine together, at your own pace.',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: textColor,
                                ),
                              ),
                            ],
                          );

                          if (constraints.maxWidth < 520) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                content,
                                const SizedBox(height: 18),
                                FilledButton(
                                  onPressed: onGetStarted,
                                  child: const Text('See today’s routine'),
                                ),
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: content),
                              const SizedBox(width: 20),
                              FilledButton(
                                onPressed: onGetStarted,
                                child: const Text('See today’s routine'),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Local preview: routine progress is held in memory and resets when you close the app.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCards(
    BuildContext context,
    List<(IconData, String, String, Color)> cards, {
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth >= 700
            ? (constraints.maxWidth - 24) / 3
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (icon, title, description, color) in cards)
              SizedBox(
                width: cardWidth,
                child: Card(
                  color: isDark
                      ? theme.colorScheme.surfaceContainerHigh
                      : color,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: isDark
                              ? theme.colorScheme.secondaryContainer
                              : Colors.white,
                          child: Icon(
                            icon,
                            color: isDark
                                ? theme.colorScheme.onSecondaryContainer
                                : theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? theme.colorScheme.onSurface
                                : const Color(0xFF34433D),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                            color: isDark
                                ? theme.colorScheme.onSurfaceVariant
                                : const Color(0xFF58635D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
