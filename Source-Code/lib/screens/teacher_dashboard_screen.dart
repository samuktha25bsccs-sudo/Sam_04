import 'package:material_ui/material_ui.dart';

import '../models/child_profile.dart';
import '../models/routine_activity.dart';
import '../models/routine_period.dart';
import '../models/routine_step.dart';
import '../providers/child_profile_store.dart';
import '../providers/routine_session.dart';
import '../providers/teacher_workspace_store.dart';
import '../theme/app_theme.dart';

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({
    super.key,
    required this.profiles,
    required this.workspace,
    required this.session,
    required this.onNavigate,
    required this.onParentView,
    required this.selectedPeriod,
    required this.onPeriodChanged,
    this.isParentMode = false,
  });

  final ChildProfileStore profiles;
  final TeacherWorkspaceStore workspace;
  final RoutineSession session;
  final ValueChanged<int> onNavigate;
  final VoidCallback onParentView;
  final RoutinePeriod selectedPeriod;
  final ValueChanged<RoutinePeriod> onPeriodChanged;
  final bool isParentMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selectedProfile = isParentMode
        ? profiles.activeProfile
        : _selectedAssignedProfile;
    final activities = selectedProfile == null
        ? const <RoutineActivity>[]
        : workspace.activitiesFor(selectedProfile.id, period: selectedPeriod);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isParentMode ? 'Routine builder' : 'Teacher dashboard',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onParentView,
                icon: Icon(
                  isParentMode
                      ? Icons.check_rounded
                      : Icons.family_restroom_rounded,
                ),
                label: Text(isParentMode ? 'Done' : 'Parent view'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isParentMode
                ? 'Create a predictable routine for each part of the day.'
                : 'Manage local child assignments, routines, and progress.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: colors.secondaryContainer,
            child: ListTile(
              leading: const Icon(Icons.devices_rounded),
              title: const Text('This device only'),
              subtitle: Text(
                isParentMode
                    ? 'Your routine changes are saved on this device.'
                    : 'Assignments and routine edits are not shared with parent accounts.',
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (isParentMode) ...[
            _TeacherSectionTitle(title: 'Choose a child'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final profile in profiles.profiles)
                  ChoiceChip(
                    key: ValueKey('builder-profile-${profile.id}'),
                    avatar: Text(profile.avatar),
                    label: Text(profile.nickname),
                    selected: profile.id == profiles.activeProfileId,
                    onSelected: (_) => _selectChild(context, profile),
                  ),
              ],
            ),
          ] else ...[
            _TeacherSectionTitle(
              title: 'Assigned children',
              trailing: Text(
                '${workspace.assignedProfileIds.length}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (profiles.profiles.isEmpty)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.person_outline_rounded),
                  title: Text('No child profiles on this device'),
                  subtitle: Text('Add a profile from Parent view first.'),
                ),
              )
            else
              for (final profile in profiles.profiles)
                _ChildAssignmentTile(
                  key: ValueKey('teacher-assignment-${profile.id}'),
                  profile: profile,
                  assigned: workspace.isAssigned(profile.id),
                  selected: selectedProfile?.id == profile.id,
                  onSelect: () => _selectChild(context, profile),
                  onAssignmentChanged: (assigned) =>
                      _setAssignment(context, profile, assigned),
                ),
            if (profiles.profiles.isNotEmpty &&
                workspace.assignedProfileIds.isEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Turn on a child’s assignment to manage their routine here.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
          if (selectedProfile != null) ...[
            const SizedBox(height: 24),
            _TeacherSectionTitle(title: 'Choose a time of day'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final period in RoutinePeriod.values)
                  ChoiceChip(
                    key: ValueKey('builder-period-${period.name}'),
                    label: Text(period.label),
                    selected: period == selectedPeriod,
                    onSelected: (_) => onPeriodChanged(period),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _TeacherSectionTitle(
              title: 'Progress for ${selectedProfile.nickname}',
              trailing: isParentMode
                  ? null
                  : TextButton(
                      onPressed: () => onNavigate(2),
                      child: const Text('Full progress'),
                    ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${session.completedCount} of ${session.totalCount} activities done',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: session.totalCount == 0
                          ? 0
                          : session.completedCount / session.totalCount,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      semanticsLabel: 'Assigned child routine progress',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${session.stars} ${session.stars == 1 ? 'star' : 'stars'} earned today',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _TeacherSectionTitle(
              title:
                  '${selectedPeriod.label} routine for ${selectedProfile.nickname}',
              trailing: FilledButton.icon(
                key: const ValueKey('teacher-add-activity'),
                onPressed: () => _editActivity(context, selectedProfile),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add activity'),
              ),
            ),
            const SizedBox(height: 8),
            for (final activity in activities)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    child: Text(
                      activity.picture,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                  title: Text(
                    activity.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${activity.durationMinutes} minutes'),
                  trailing: Wrap(
                    spacing: 0,
                    children: [
                      IconButton(
                        key: ValueKey('teacher-edit-${activity.id}'),
                        tooltip: 'Edit ${activity.title}',
                        onPressed: () =>
                            _editActivity(context, selectedProfile, activity),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        key: ValueKey('teacher-delete-${activity.id}'),
                        tooltip: 'Remove ${activity.title}',
                        onPressed: activities.length == 1
                            ? null
                            : () => _removeActivity(
                                context,
                                selectedProfile,
                                activity,
                                activities,
                              ),
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Card(
              color: theme.brightness == Brightness.dark
                  ? colors.tertiaryContainer
                  : AppTheme.peachSurface,
              child: const ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('Routine progress is session-only'),
                subtitle: Text(
                  'Activity changes are saved on this device. Progress resets when the app closes.',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  ChildProfile? get _selectedAssignedProfile {
    final activeProfile = profiles.activeProfile;
    if (activeProfile == null || !workspace.isAssigned(activeProfile.id)) {
      return null;
    }
    return activeProfile;
  }

  Future<void> _setAssignment(
    BuildContext context,
    ChildProfile profile,
    bool assigned,
  ) async {
    try {
      await workspace.setAssigned(profile.id, assigned);
      if (assigned) {
        await profiles.selectProfile(profile.id);
      }
    } on ArgumentError catch (error) {
      if (context.mounted) {
        _showError(context, error.message.toString());
      }
    } on StateError catch (error) {
      if (context.mounted) {
        _showError(context, error.message.toString());
      }
    } on TeacherWorkspaceException catch (error) {
      if (context.mounted) {
        _showError(context, error.message);
      }
    } on ProfileStoreException catch (error) {
      if (context.mounted) {
        _showError(context, error.message);
      }
    }
  }

  Future<void> _selectChild(BuildContext context, ChildProfile profile) async {
    if (!isParentMode && !workspace.isAssigned(profile.id)) {
      return;
    }
    try {
      await profiles.selectProfile(profile.id);
    } on ArgumentError catch (error) {
      if (context.mounted) {
        _showError(context, error.message.toString());
      }
    } on StateError catch (error) {
      if (context.mounted) {
        _showError(context, error.message.toString());
      }
    } on ProfileStoreException catch (error) {
      if (context.mounted) {
        _showError(context, error.message);
      }
    }
  }

  Future<void> _editActivity(
    BuildContext context,
    ChildProfile profile, [
    RoutineActivity? activity,
  ]) async {
    final updatedActivity = await showDialog<RoutineActivity>(
      context: context,
      builder: (context) => _RoutineActivityDialog(activity: activity),
    );
    if (updatedActivity == null || !context.mounted) {
      return;
    }

    final current = workspace.activitiesFor(profile.id, period: selectedPeriod);
    final next = [...current];
    final index = next.indexWhere((item) => item.id == updatedActivity.id);
    if (index == -1) {
      next.add(updatedActivity);
    } else {
      next[index] = updatedActivity;
    }
    await _saveRoutine(context, profile, next);
  }

  Future<void> _removeActivity(
    BuildContext context,
    ChildProfile profile,
    RoutineActivity activity,
    List<RoutineActivity> activities,
  ) async {
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this activity?'),
        content: Text('“${activity.title}” will be removed from this routine.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (shouldRemove != true || !context.mounted) {
      return;
    }
    await _saveRoutine(
      context,
      profile,
      activities.where((item) => item.id != activity.id).toList(),
    );
  }

  Future<void> _saveRoutine(
    BuildContext context,
    ChildProfile profile,
    List<RoutineActivity> activities,
  ) async {
    try {
      if (isParentMode) {
        await workspace.saveRoutineForProfile(
          profile.id,
          activities,
          period: selectedPeriod,
        );
      } else {
        await workspace.saveRoutine(
          profile.id,
          activities,
          period: selectedPeriod,
        );
      }
    } on ArgumentError catch (error) {
      if (context.mounted) {
        _showError(context, error.message.toString());
      }
    } on StateError catch (error) {
      if (context.mounted) {
        _showError(context, error.message.toString());
      }
    } on TeacherWorkspaceException catch (error) {
      if (context.mounted) {
        _showError(context, error.message);
      }
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Could not save routine: $message')));
  }
}

class _ChildAssignmentTile extends StatelessWidget {
  const _ChildAssignmentTile({
    super.key,
    required this.profile,
    required this.assigned,
    required this.selected,
    required this.onSelect,
    required this.onAssignmentChanged,
  });

  final ChildProfile profile;
  final bool assigned;
  final bool selected;
  final VoidCallback onSelect;
  final ValueChanged<bool> onAssignmentChanged;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: assigned ? onSelect : null,
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        child: Text(profile.avatar, style: const TextStyle(fontSize: 22)),
      ),
      title: Text(
        profile.nickname,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        selected
            ? 'Selected for routine management'
            : assigned
            ? 'Assigned on this device'
            : 'Not assigned',
      ),
      trailing: Switch(
        key: ValueKey('teacher-assignment-${profile.id}'),
        value: assigned,
        onChanged: onAssignmentChanged,
      ),
    ),
  );
}

class _TeacherSectionTitle extends StatelessWidget {
  const _TeacherSectionTitle({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      trailing ?? const SizedBox.shrink(),
    ],
  );
}

class _RoutineActivityDialog extends StatefulWidget {
  const _RoutineActivityDialog({this.activity});

  final RoutineActivity? activity;

  @override
  State<_RoutineActivityDialog> createState() => _RoutineActivityDialogState();
}

class _RoutineActivityDialogState extends State<_RoutineActivityDialog> {
  static const _pictures = [
    '🧼',
    '🛁',
    '👕',
    '🪥',
    '🥣',
    '🎒',
    '📚',
    '🛏️',
    '🧸',
    '🌿',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  final List<_ActivityStepDraft> _steps = [];
  late String _selectedPicture;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.activity?.title);
    _durationController = TextEditingController(
      text: '${widget.activity?.durationMinutes ?? 5}',
    );
    _selectedPicture = widget.activity?.picture ?? _pictures.first;
    final savedSteps = widget.activity?.steps ?? const <RoutineStep>[];
    if (savedSteps.isNotEmpty) {
      _steps.addAll(
        savedSteps.map(
          (step) => _ActivityStepDraft(
            id: step.id,
            instruction: step.instruction,
            picture: step.picture,
          ),
        ),
      );
    } else {
      _steps.add(
        _ActivityStepDraft(
          id: 'step-${DateTime.now().microsecondsSinceEpoch}',
          instruction: '',
          picture: _selectedPicture,
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    for (final step in _steps) {
      step.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.activity == null ? 'Add activity' : 'Edit activity'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              key: const ValueKey('teacher-activity-title'),
              controller: _titleController,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Activity name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter an activity name.'
                  : null,
            ),
            TextFormField(
              key: const ValueKey('teacher-activity-duration'),
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Minutes',
                helperText: 'Choose 1 to 120 minutes.',
              ),
              validator: (value) {
                final minutes = int.tryParse(value ?? '');
                return minutes == null || minutes < 1 || minutes > 120
                    ? 'Enter a number from 1 to 120.'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            Text('Picture', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final picture in _pictures)
                  ChoiceChip(
                    label: Text(picture, style: const TextStyle(fontSize: 20)),
                    selected: _selectedPicture == picture,
                    onSelected: (_) => setState(() {
                      _selectedPicture = picture;
                      if (_steps.length == 1 &&
                          _steps.single.controller.text.trim().isEmpty) {
                        _steps.single.picture = picture;
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Small steps', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            for (var index = 0; index < _steps.length; index++)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 14, right: 8),
                    child: Text(
                      _steps[index].picture,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  Expanded(
                    child: TextFormField(
                      key: ValueKey('teacher-step-instruction-$index'),
                      controller: _steps[index].controller,
                      maxLength: 100,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: 'Step ${index + 1}',
                        hintText: 'One small action',
                        counterText: '',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Add a short instruction.'
                          : null,
                    ),
                  ),
                  if (_steps.length > 1)
                    IconButton(
                      key: ValueKey('teacher-remove-step-$index'),
                      tooltip: 'Remove step ${index + 1}',
                      onPressed: () => setState(() {
                        _steps.removeAt(index).dispose();
                      }),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                ],
              ),
            if (_steps.length < 8)
              TextButton.icon(
                key: const ValueKey('teacher-add-step'),
                onPressed: () => setState(() {
                  _steps.add(
                    _ActivityStepDraft(
                      id: 'step-${DateTime.now().microsecondsSinceEpoch}-${_steps.length}',
                      instruction: '',
                      picture: _selectedPicture,
                    ),
                  );
                }),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add a small step'),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save activity')),
    ],
  );

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      RoutineActivity(
        id:
            widget.activity?.id ??
            'activity-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleController.text.trim(),
        picture: _selectedPicture,
        durationMinutes: int.parse(_durationController.text),
        steps: [
          for (final step in _steps)
            RoutineStep(
              id: step.id,
              instruction: step.controller.text.trim(),
              picture: step.picture,
            ),
        ],
      ),
    );
  }
}

class _ActivityStepDraft {
  _ActivityStepDraft({
    required this.id,
    required String instruction,
    required this.picture,
  }) : controller = TextEditingController(text: instruction);

  final String id;
  final TextEditingController controller;
  String picture;

  void dispose() => controller.dispose();
}
