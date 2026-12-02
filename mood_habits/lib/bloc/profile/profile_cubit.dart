import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/profile_repository.dart';
import '../../models/user_profile.dart';

/// Состояние — сам профиль (null, пока не загружен).
class ProfileCubit extends Cubit<UserProfile?> {
  ProfileCubit(this._repository) : super(null);

  final ProfileRepository _repository;

  void load(String uid, String email) {
    final saved = _repository.get(uid);
    if (saved != null) {
      emit(saved);
    } else {
      final profile = UserProfile(
        uid: uid,
        email: email,
        name: email.contains('@') ? email.split('@').first : 'Пользователь',
      );
      _repository.save(profile);
      emit(profile);
    }
  }

  Future<void> updateName(String name) => _update(state?.copyWith(name: name));

  Future<void> updateAvatar(String path) => _update(state?.copyWith(avatarPath: path));

  Future<void> removeAvatar() => _update(state?.copyWith(clearAvatar: true));

  Future<void> _update(UserProfile? profile) async {
    if (profile == null) return;
    await _repository.save(profile);
    if (isClosed) return;
    emit(profile);
  }
}

