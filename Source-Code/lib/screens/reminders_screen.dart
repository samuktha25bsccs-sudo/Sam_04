import 'package:material_ui/material_ui.dart';

import '../models/activity_reminder.dart';
import '../models/routine_period.dart';
import '../providers/child_profile_store.dart';
import '../providers/reminder_store.dart';
import '../providers/teacher_workspace_store.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({
    super.key,
    required this.profiles,
    required this.workspace,
    required this.reminders,
  });

  final ChildProfileStore profiles;
  final TeacherWorkspaceStore workspace;
  final ReminderStore reminders;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Routine reminders')),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: widget.reminders,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                color: colors.secondaryContainer,
                child: const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    'Choose a daily time for an activity. Android sends a '
                    'device reminder; on a laptop or browser, keep AutiRoutine '
                    'open to receive an in-app reminder.',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const ValueKey('add-activity-reminder'),
                onPressed: widget.profiles.profiles.isEmpty
                    ? null
                    : () => _editReminder(context),
                icon: const Icon(Icons.add_alarm_rounded),
                label: const Text('Add a daily reminder'),
              ),
              const SizedBox(height: 12),
              if (widget.profiles.profiles.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.child_care_rounded),
                    title: Text('Add a child profile first'),
                    subtitle: Text(
                      'Reminders are linked to a child’s routine.',
                    ),
                  ),
                )
              else if (widget.reminders.reminders.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.notifications_none_rounded),
                    title: Text('No reminders yet'),
                    subtitle: Text(
                      'Add a reminder to make an activity easier to anticipate.',
                    ),
                  ),
                )
              else
                for (final reminder in widget.reminders.reminders)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(reminder.activityPicture),
                      ),
                      title: Text(reminder.activityTitle),
                      subtitle: Text(
                        '${reminder.profileName} · '
                        '${_periodLabel(reminder.period)} · '
                        '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: reminder.hour, minute: reminder.minute))}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            key: ValueKey('reminder-enabled-${reminder.id}'),
                            value: reminder.enabled,
                            onChanged: (enabled) => _runStoreAction(
                              () => widget.reminders.setEnabled(
                                reminder.id,
                                enabled,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete reminder',
                            onPressed: () => _runStoreAction(
                              () =>
                                  widget.reminders.deleteReminder(reminder.id),
                            ),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editReminder(BuildContext context) async {
    final existing = await _showReminderDialog(context);
    if (existing == null || !context.mounted) {
      return;
    }
    await _runStoreAction(() => widget.reminders.addReminder(existing));
  }

  Future<ActivityReminder?> _showReminderDialog(BuildContext context) async {
    final profiles = widget.profiles.profiles;
    if (profiles.isEmpty) {
      return null;
    }
    var profileId = widget.profiles.activeProfileId ?? profiles.first.id;
    var period = RoutinePeriod.morning;
    var activities = widget.workspace.activitiesFor(profileId, period: period);
    var activityId = activities.first.id;
    var time = const TimeOfDay(hour: 8, minute: 0);

    return showDialog<ActivityReminder>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          activities = widget.workspace.activitiesFor(
            profileId,
            period: period,
          );
          if (!activities.any((activity) => activity.id == activityId)) {
            activityId = activities.first.id;
          }
          return AlertDialog(
            title: const Text('Set a daily reminder'),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440, maxHeight: 440),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: profileId,
                      decoration: const InputDecoration(labelText: 'Child'),
                      items: [
                        for (final profile in profiles)
                          DropdownMenuItem(
                            value: profile.id,
                            child: Text(profile.nickname),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setDialogState(() {
                          profileId = value;
                          activities = widget.workspace.activitiesFor(
                            profileId,
                            period: period,
                          );
                          activityId = activities.first.id;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<RoutinePeriod>(
                      isExpanded: true,
                      initialValue: period,
                      decoration: const InputDecoration(
                        labelText: 'Part of day',
                      ),
                      items: [
                        for (final value in RoutinePeriod.values)
                          DropdownMenuItem(
                            value: value,
                            child: Text(_periodLabel(value)),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setDialogState(() {
                          period = value;
                          activities = widget.workspace.activitiesFor(
                            profileId,
                            period: period,
                          );
                          activityId = activities.first.id;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: activityId,
                      decoration: const InputDecoration(labelText: 'Activity'),
                      items: [
                        for (final activity in activities)
                          DropdownMenuItem(
                            value: activity.id,
                            child: Text(
                              '${activity.picture} ${activity.title}',
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => activityId = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final selected = await showTimePicker(
                          context: context,
                          initialTime: time,
                        );
                        if (selected != null) {
                          setDialogState(() => time = selected);
                        }
                      },
                      icon: const Icon(Icons.schedule_rounded),
                      label: Text(
                        'Every day at '
                        '${MaterialLocalizations.of(context).formatTimeOfDay(time)}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final profile = profiles.firstWhere(
                    (item) => item.id == profileId,
                  );
                  final activity = activities.firstWhere(
                    (item) => item.id == activityId,
                  );
                  Navigator.of(dialogContext).pop(
                    ActivityReminder(
                      id: 0,
                      profileId: profile.id,
                      profileName: profile.nickname,
                      period: period,
                      activityId: activity.id,
                      activityTitle: activity.title,
                      activityPicture: activity.picture,
                      hour: time.hour,
                      minute: time.minute,
                    ),
                  );
                },
                child: const Text('Save reminder'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _runStoreAction(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_errorMessage(error))));
      }
    }
  }

  String _errorMessage(Object error) => switch (error) {
    ReminderStoreException(:final message) => message,
    _ => 'The reminder could not be updated: $error',
  };

  String _periodLabel(RoutinePeriod period) => switch (period) {
    RoutinePeriod.morning => 'Morning',
    RoutinePeriod.afternoon => 'Afternoon',
    RoutinePeriod.evening => 'Evening',
    RoutinePeriod.night => 'Night',
  };
}
