import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/routine_screen.dart';
import 'screens/support_screen.dart';
import 'providers/child_profile_store.dart';
import 'providers/routine_session.dart';
import 'theme/app_theme.dart';

class AutiRoutineApp extends StatefulWidget {
  const AutiRoutineApp({super.key});

  @override
  State<AutiRoutineApp> createState() => _AutiRoutineAppState();
}

class _AutiRoutineAppState extends State<AutiRoutineApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  final RoutineSession _session = RoutineSession();
  final ChildProfileStore _profiles = ChildProfileStore();
  int _selectedIndex = 0;
  bool _showLanding = true;
  late Future<void> _profilesReady;

  @override
  void initState() {
    super.initState();
    _session.addListener(_refresh);
    _profiles.addListener(_onProfilesChanged);
    _profilesReady = _loadProfiles();
  }

  @override
  void dispose() {
    _session
      ..removeListener(_refresh)
      ..dispose();
    _profiles
      ..removeListener(_onProfilesChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _loadProfiles() async {
    await _profiles.load();
    _session.selectProfile(_profiles.activeProfileId);
  }

  void _onProfilesChanged() {
    _session.selectProfile(_profiles.activeProfileId);
    _refresh();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        session: _session,
        profiles: _profiles,
        onNavigate: (index) => setState(() => _selectedIndex = index),
      ),
      RoutineScreen(session: _session),
      ProgressScreen(session: _session),
      const SupportScreen(),
    ];

    return MaterialApp(
      title: 'AutiRoutine',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: FutureBuilder<void>(
        future: _profilesReady,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 40),
                        const SizedBox(height: 12),
                        const Text(
                          'Child profiles could not be loaded from this device.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () {
                            setState(() => _profilesReady = _loadProfiles());
                          },
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: SafeArea(
                child: Center(child: Text('Loading your local profiles…')),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 800;
              final navDestinations = const [
                _AppDestination(Icons.home_outlined, Icons.home, 'Today'),
                _AppDestination(
                  Icons.view_agenda_outlined,
                  Icons.view_agenda,
                  'Schedule',
                ),
                _AppDestination(
                  Icons.emoji_events_outlined,
                  Icons.emoji_events,
                  'Progress',
                ),
                _AppDestination(Icons.forum_outlined, Icons.forum, 'Support'),
              ];

              if (_showLanding) {
                return LandingScreen(
                  onGetStarted: () => setState(() => _showLanding = false),
                );
              }

              return Scaffold(
                body: Row(
                  children: [
                    if (isWide)
                      NavigationRail(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (index) =>
                            setState(() => _selectedIndex = index),
                        extended: constraints.maxWidth >= 1200,
                        minExtendedWidth: 208,
                        backgroundColor: Colors.white,
                        leading: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Icon(
                            Icons.sunny,
                            color: Theme.of(context).colorScheme.primary,
                            size: 30,
                          ),
                        ),
                        destinations: [
                          for (final destination in navDestinations)
                            NavigationRailDestination(
                              icon: Icon(destination.icon),
                              selectedIcon: Icon(destination.selectedIcon),
                              label: Text(destination.label),
                            ),
                        ],
                      ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        reverseDuration: const Duration(milliseconds: 180),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.018),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(_selectedIndex),
                          child: destinations[_selectedIndex],
                        ),
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: isWide
                    ? null
                    : NavigationBar(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (index) =>
                            setState(() => _selectedIndex = index),
                        destinations: [
                          for (final destination in navDestinations)
                            NavigationDestination(
                              icon: Icon(destination.icon),
                              selectedIcon: Icon(destination.selectedIcon),
                              label: destination.label,
                            ),
                        ],
                      ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AppDestination {
  const _AppDestination(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
