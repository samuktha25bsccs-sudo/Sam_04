import 'package:material_ui/material_ui.dart';

import '../models/child_profile.dart';
import '../providers/child_profile_store.dart';
import '../providers/routine_session.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.session,
    required this.profiles,
    required this.onNavigate,
    required this.onOpenChildView,
    required this.onOpenTeacherView,
    required this.onOpenRoutineBuilder,
    required this.onOpenReminders,
  });

  final RoutineSession session;
  final ChildProfileStore profiles;
  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenChildView;
  final VoidCallback onOpenTeacherView;
  final ValueChanged<BuildContext> onOpenRoutineBuilder;
  final ValueChanged<BuildContext> onOpenReminders;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final activeProfile = profiles.activeProfile;
    final nextActivity = session.nextActivity;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
        children: [
          Text(
            'AutiRoutine',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Parent dashboard',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'A calm overview of today’s routine, progress, and little wins.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Children',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (activeProfile != null)
                OutlinedButton.icon(
                  onPressed: onOpenChildView,
                  icon: const Icon(Icons.child_care_rounded),
                  label: const Text('Child dashboard'),
                ),
              if (activeProfile != null)
                OutlinedButton.icon(
                  onPressed: onOpenTeacherView,
                  icon: const Icon(Icons.school_outlined),
                  label: const Text('Teacher dashboard'),
                ),
              if (activeProfile != null)
                OutlinedButton.icon(
                  key: const ValueKey('open-routine-builder'),
                  onPressed: () => onOpenRoutineBuilder(context),
                  icon: const Icon(Icons.edit_calendar_outlined),
                  label: const Text('Build routines'),
                ),
              OutlinedButton.icon(
                key: const ValueKey('open-activity-reminders'),
                onPressed: () => onOpenReminders(context),
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Reminders'),
              ),
              OutlinedButton.icon(
                onPressed: () => _addProfile(context),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Add child'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (profiles.profiles.isEmpty)
            _NoProfilesCard(onAddProfile: () => _addProfile(context))
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final profile in profiles.profiles)
                  ChoiceChip(
                    avatar: Text(profile.avatar),
                    label: Text(profile.nickname),
                    selected: profile.id == profiles.activeProfileId,
                    onSelected: profile.id == profiles.activeProfileId
                        ? null
                        : (_) => _selectProfile(context, profile.id),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              color: isDark ? colors.primaryContainer : AppTheme.mintSurface,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.white,
                  child: Text(
                    activeProfile!.avatar,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                title: Text(
                  activeProfile.nickname,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? colors.onPrimaryContainer
                        : const Color(0xFF283832),
                  ),
                ),
                subtitle: Text(
                  'Selected child profile',
                  style: TextStyle(
                    color: isDark
                        ? colors.onPrimaryContainer
                        : const Color(0xFF45574F),
                  ),
                ),
                trailing: IconButton(
                  key: const ValueKey('edit-child-profile'),
                  tooltip: 'Edit ${activeProfile.nickname}',
                  onPressed: () => _editProfile(context, activeProfile),
                  icon: Icon(
                    Icons.edit_outlined,
                    color: isDark
                        ? colors.onPrimaryContainer
                        : const Color(0xFF4C8276),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 28),
          _SectionTitle(
            title: 'Today’s routine',
            trailing: TextButton(
              onPressed: () => onNavigate(1),
              child: const Text('Open schedule'),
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
                    activeProfile == null
                        ? 'Add a child profile to start tracking a routine.'
                        : '${session.completedCount} of ${session.totalCount} activities done',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: activeProfile == null || session.totalCount == 0
                        ? 0
                        : session.completedCount / session.totalCount,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    semanticsLabel: 'Activities completed today',
                  ),
                  if (activeProfile != null) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          nextActivity == null
                              ? Icons.check_circle_outline_rounded
                              : Icons.arrow_forward_rounded,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            nextActivity == null
                                ? 'All routine steps completed'
                                : 'Up next: ${nextActivity.title}',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: 'Rewards'),
          const SizedBox(height: 8),
          Card(
            color: isDark ? colors.tertiaryContainer : AppTheme.peachSurface,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 8,
              ),
              leading: Icon(
                Icons.star_rounded,
                size: 38,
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
                'One star for each completed activity',
                style: TextStyle(
                  color: isDark
                      ? colors.onTertiaryContainer
                      : const Color(0xFF765322),
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => onNavigate(2),
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: 'Notifications'),
          const SizedBox(height: 8),
          Card(
            child: session.completedActivities.isEmpty
                ? const ListTile(
                    leading: Icon(Icons.notifications_none_rounded),
                    title: Text('No activity updates yet'),
                    subtitle: Text('Completed routine steps will appear here.'),
                  )
                : Column(
                    children: [
                      for (final activity
                          in session.completedActivities.reversed.take(3))
                        ListTile(
                          leading: const Icon(Icons.check_circle_outline),
                          title: Text('${activity.title} completed'),
                          subtitle: const Text('Routine progress updated'),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 20),
          Text(
            'Nicknames and avatars are saved on this device only. Routine progress resets when the app closes.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addProfile(BuildContext context) async {
    final draft = await showDialog<_ProfileDraft>(
      context: context,
      builder: (context) => const _AddProfileDialog(),
    );
    if (draft == null || !context.mounted) {
      return;
    }

    try {
      await profiles.addProfile(nickname: draft.nickname, avatar: draft.avatar);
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

  Future<void> _editProfile(BuildContext context, ChildProfile profile) async {
    final draft = await showDialog<_ProfileDraft>(
      context: context,
      builder: (context) => _AddProfileDialog(profile: profile),
    );
    if (draft == null || !context.mounted) {
      return;
    }

    try {
      await profiles.updateProfile(
        profileId: profile.id,
        nickname: draft.nickname,
        avatar: draft.avatar,
      );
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

  Future<void> _selectProfile(BuildContext context, String profileId) async {
    try {
      await profiles.selectProfile(profileId);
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

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not update profile: $message')),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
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
}

class _NoProfilesCard extends StatelessWidget {
  const _NoProfilesCard({required this.onAddProfile});

  final VoidCallback onAddProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.face_retouching_natural_rounded,
              size: 34,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            const SizedBox(height: 12),
            Text(
              'No child profiles yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Add a nickname and choose an avatar to personalize this dashboard.',
              style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAddProfile,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Add child profile'),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _ProfileDraft = ({String nickname, String avatar});

class _AddProfileDialog extends StatefulWidget {
  const _AddProfileDialog({this.profile});

  final ChildProfile? profile;

  @override
  State<_AddProfileDialog> createState() => _AddProfileDialogState();
}

class _AddProfileDialogState extends State<_AddProfileDialog> {
  static const _avatars = ['🌱', '🦋', '🐢', '🌈', '⭐'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nicknameController;
  late String _selectedAvatar;

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(text: widget.profile?.nickname);
    _selectedAvatar = widget.profile?.avatar ?? _avatars.first;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.profile == null ? 'Add child profile' : 'Edit child profile',
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nicknameController,
              autofocus: true,
              maxLength: 24,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Child’s nickname',
                helperText: 'Use a nickname; avoid sensitive details.',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a nickname.'
                  : null,
            ),
            const SizedBox(height: 8),
            Text(
              'Choose an avatar',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final avatar in _avatars)
                  ChoiceChip(
                    label: Text(avatar, style: const TextStyle(fontSize: 20)),
                    selected: _selectedAvatar == avatar,
                    onSelected: (_) => setState(() => _selectedAvatar = avatar),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.profile == null ? 'Save profile' : 'Save changes'),
        ),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(
      context,
    ).pop((nickname: _nicknameController.text.trim(), avatar: _selectedAvatar));
  }
}
