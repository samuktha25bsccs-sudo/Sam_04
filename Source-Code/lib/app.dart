import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'screens/child_dashboard_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/reminders_screen.dart';
import 'screens/routine_screen.dart';
import 'screens/support_screen.dart';
import 'screens/teacher_dashboard_screen.dart';
import 'providers/child_profile_store.dart';
import 'providers/routine_session.dart';
import 'providers/teacher_workspace_store.dart';
import 'providers/reminder_store.dart';
import 'models/routine_activity.dart';
import 'models/routine_period.dart';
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
  final TeacherWorkspaceStore _teacherWorkspace = TeacherWorkspaceStore();
  final ReminderStore _reminders = ReminderStore();
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final Timer _reminderTicker;
  int _selectedIndex = 0;
  RoutinePeriod _selectedRoutinePeriod = RoutinePeriod.morning;
  bool _showLanding = true;
  bool _isChildView = false;
  bool _isTeacherView = false;
  late Future<void> _profilesReady;

  @override
  void initState() {
    super.initState();
    _session.addListener(_refresh);
    _profiles.addListener(_onProfilesChanged);
    _teacherWorkspace.addListener(_onTeacherWorkspaceChanged);
    _profilesReady = _loadProfiles();
    _reminderTicker = Timer.periodic(
      const Duration(seconds: 20),
      (_) => _checkDueReminders(),
    );
  }

  @override
  void dispose() {
    _session
      ..removeListener(_refresh)
      ..dispose();
    _profiles
      ..removeListener(_onProfilesChanged)
      ..dispose();
    _teacherWorkspace
      ..removeListener(_onTeacherWorkspaceChanged)
      ..dispose();
    _reminderTicker.cancel();
    _reminders.dispose();
    super.dispose();
  }

  Future<void> _loadProfiles() async {
    await _profiles.load();
    await _teacherWorkspace.load();
    await _reminders.load();
    _applyActiveRoutine();
  }

  void _checkDueReminders() {
    final due = _reminders.dueInAppReminders(DateTime.now());
    if (due.isEmpty || !mounted) {
      return;
    }
    final reminders = due
        .map(
          (reminder) => '${reminder.activityPicture} ${reminder.activityTitle}',
        )
        .join(', ');
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text('Coming up: $reminders')),
    );
  }

  void _onProfilesChanged() {
    _session.selectRoutine(_profiles.activeProfileId, _selectedRoutinePeriod);
    if (_teacherWorkspace.isLoaded) {
      _applyActiveRoutine();
    }
    _refresh();
  }

  void _onTeacherWorkspaceChanged() {
    if (_profiles.activeProfileId != null) {
      _applyActiveRoutine();
    }
    _refresh();
  }

  void _applyActiveRoutine() {
    final profileId = _profiles.activeProfileId;
    _session.selectRoutine(profileId, _selectedRoutinePeriod);
    _session.setActiveActivities(
      profileId == null
          ? defaultRoutineActivitiesFor(_selectedRoutinePeriod)
          : _teacherWorkspace.activitiesFor(
              profileId,
              period: _selectedRoutinePeriod,
            ),
    );
  }

  void _selectRoutinePeriod(RoutinePeriod period) {
    if (_selectedRoutinePeriod == period) {
      return;
    }
    _selectedRoutinePeriod = period;
    _applyActiveRoutine();
  }

  Future<void> _openRoutineBuilder(BuildContext context) async {
    var routePeriod = _selectedRoutinePeriod;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => StatefulBuilder(
          builder: (context, setRouteState) => AnimatedBuilder(
            animation: Listenable.merge([
              _profiles,
              _teacherWorkspace,
              _session,
            ]),
            builder: (context, _) => Scaffold(
              body: TeacherDashboardScreen(
                profiles: _profiles,
                workspace: _teacherWorkspace,
                session: _session,
                isParentMode: true,
                selectedPeriod: routePeriod,
                onPeriodChanged: (period) {
                  setRouteState(() => routePeriod = period);
                  _selectRoutinePeriod(period);
                },
                onNavigate: (index) {
                  Navigator.of(routeContext).pop();
                  setState(() => _selectedIndex = index);
                },
                onParentView: () => Navigator.of(routeContext).pop(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openTeacherView() {
    setState(() {
      _isChildView = false;
      _isTeacherView = true;
      _selectedIndex = 0;
    });
  }

  void _openParentView() {
    setState(() {
      _isChildView = false;
      _isTeacherView = false;
      _selectedIndex = 0;
    });
  }

  void _openChildView() {
    setState(() {
      _isChildView = true;
      _isTeacherView = false;
      _selectedIndex = 0;
    });
  }

  Future<void> _openReminders(BuildContext context) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => RemindersScreen(
            profiles: _profiles,
            workspace: _teacherWorkspace,
            reminders: _reminders,
          ),
        ),
      );

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      if (_isTeacherView)
        TeacherDashboardScreen(
          profiles: _profiles,
          workspace: _teacherWorkspace,
          session: _session,
          onNavigate: (index) => setState(() => _selectedIndex = index),
          onParentView: _openParentView,
          selectedPeriod: _selectedRoutinePeriod,
          onPeriodChanged: _selectRoutinePeriod,
        )
      else if (_isChildView)
        ChildDashboardScreen(
          profile: _profiles.activeProfile!,
          session: _session,
          onNavigate: (index) => setState(() => _selectedIndex = index),
          onParentView: _openParentView,
        )
      else
        DashboardScreen(
          session: _session,
          profiles: _profiles,
          onNavigate: (index) => setState(() => _selectedIndex = index),
          onOpenChildView: _openChildView,
          onOpenTeacherView: _openTeacherView,
          onOpenRoutineBuilder: _openRoutineBuilder,
          onOpenReminders: _openReminders,
        ),
      RoutineScreen(
        session: _session,
        selectedPeriod: _selectedRoutinePeriod,
        onPeriodChanged: _selectRoutinePeriod,
      ),
      ProgressScreen(session: _session),
      const SupportScreen(),
    ];

    return MaterialApp(
      scaffoldMessengerKey: _scaffoldMessengerKey,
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
                          'Profiles, routines, or reminders could not be loaded.',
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
              final parentDestinations = const [
                _AppDestination(Icons.home_outlined, Icons.home, 'Today'),
                _AppDestination(
                  Icons.view_agenda_outlined,
                  Icons.view_agenda,
                  'Schedule',
                  1,
                ),
                _AppDestination(
                  Icons.emoji_events_outlined,
                  Icons.emoji_events,
                  'Progress',
                  2,
                ),
                _AppDestination(
                  Icons.forum_outlined,
                  Icons.forum,
                  'Support',
                  3,
                ),
              ];
              final childDestinations = const [
                _AppDestination(Icons.home_outlined, Icons.home, 'Home'),
                _AppDestination(
                  Icons.view_agenda_outlined,
                  Icons.view_agenda,
                  'My routine',
                  1,
                ),
                _AppDestination(
                  Icons.forum_outlined,
                  Icons.forum,
                  'I need help',
                  3,
                ),
              ];
              final teacherDestinations = const [
                _AppDestination(Icons.school_outlined, Icons.school, 'Class'),
                _AppDestination(
                  Icons.view_agenda_outlined,
                  Icons.view_agenda,
                  'Routine',
                  1,
                ),
                _AppDestination(
                  Icons.insights_outlined,
                  Icons.insights,
                  'Progress',
                  2,
                ),
                _AppDestination(
                  Icons.forum_outlined,
                  Icons.forum,
                  'Support',
                  3,
                ),
              ];
              final navDestinations = _isChildView
                  ? childDestinations
                  : _isTeacherView
                  ? teacherDestinations
                  : parentDestinations;
              final selectedDestination = navDestinations.indexWhere(
                (destination) => destination.pageIndex == _selectedIndex,
              );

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
                        selectedIndex: selectedDestination,
                        onDestinationSelected: (index) => setState(
                          () =>
                              _selectedIndex = navDestinations[index].pageIndex,
                        ),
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
                          key: ValueKey((
                            _selectedIndex,
                            _isChildView,
                            _isTeacherView,
                          )),
                          child: destinations[_selectedIndex],
                        ),
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: isWide
                    ? null
                    : NavigationBar(
                        selectedIndex: selectedDestination,
                        onDestinationSelected: (index) => setState(
                          () =>
                              _selectedIndex = navDestinations[index].pageIndex,
                        ),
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
  const _AppDestination(
    this.icon,
    this.selectedIcon,
    this.label, [
    this.pageIndex = 0,
  ]);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int pageIndex;
}
