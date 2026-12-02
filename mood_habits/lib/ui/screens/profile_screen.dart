

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/diary/diary_bloc.dart';
import '../../bloc/habits/habits_bloc.dart';
import '../../bloc/profile/profile_cubit.dart';
import '../../data/services/photo_service.dart';
import '../../models/user_profile.dart';
import '../widgets/dialogs.dart';
import 'history_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _changeAvatar(BuildContext context, UserProfile profile) async {
    final action = await showPhotoSourceSheet(context, canRemove: profile.avatarPath != null);
    if (action == null || !context.mounted) return;
    final cubit = context.read<ProfileCubit>();

    if (action == PhotoAction.remove) {
      await cubit.removeAvatar();
      return;
    }
    try {
      final path = await context.read<PhotoService>().pickAndSave(
            action == PhotoAction.camera ? ImageSource.camera : ImageSource.gallery,
            prefix: 'avatar',
          );
      if (path != null) await cubit.updateAvatar(path);
    } catch (_) {
      if (context.mounted) showSnack(context, 'Не удалось получить фото');
    }
  }

  Future<void> _editName(BuildContext context, UserProfile profile) async {
    final name = await showTextInputDialog(
      context,
      title: 'Как тебя зовут?',
      initialValue: profile.name,
      hint: 'Имя',
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    await context.read<ProfileCubit>().updateName(name);
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Выйти из аккаунта?',
      message: 'Твои привычки и записи останутся на этом устройстве.',
      confirmText: 'Выйти',
    );
    if (ok && context.mounted) context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: BlocBuilder<ProfileCubit, UserProfile?>(
        builder: (context, profile) {
          if (profile == null) return const Center(child: CircularProgressIndicator());

          final habitsState = context.watch<HabitsBloc>().state;
          final diaryState = context.watch<DiaryBloc>().state;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: GestureDetector(
                  onTap: () => _changeAvatar(context, profile),
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: scheme.primaryContainer,
                        backgroundImage: profile.avatarPath != null
                            ? savedPhoto(profile.avatarPath!)
                            : null,
                        child: profile.avatarPath == null
                            ? Icon(Icons.person, size: 56, color: scheme.onPrimaryContainer)
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: scheme.primary,
                          child: Icon(Icons.camera_alt, size: 18, color: scheme.onPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(profile.name,
                        style: textTheme.headlineSmall, overflow: TextOverflow.ellipsis),
                  ),
                  IconButton(
                    tooltip: 'Изменить имя',
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => _editName(context, profile),
                  ),
                ],
              ),
              Text(profile.email, textAlign: TextAlign.center, style: textTheme.bodyMedium),
              const SizedBox(height: 24),
              Row(
                children: [
                  _StatTile(value: '${habitsState.habits.length}', label: 'Привычек'),
                  _StatTile(value: '${diaryState.entries.length}', label: 'Записей'),
                  _StatTile(value: '${habitsState.bestStreak}', label: 'Лучшая серия'),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.history),
                      title: const Text('История записей'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.logout, color: scheme.error),
                      title: Text('Выйти', style: TextStyle(color: scheme.error)),
                      onTap: () => _logout(context),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
          child: Column(
            children: [
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(label,
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}


