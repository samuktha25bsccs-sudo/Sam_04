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
                              'A visual daily routine for autistic children and the people who support them. Move through activities at a comfortable pace.',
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
}
