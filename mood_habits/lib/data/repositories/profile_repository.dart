import 'dart:convert';

import '../../models/user_profile.dart';
import '../local/local_storage.dart';

class ProfileRepository {
  ProfileRepository(this._storage);

  final LocalStorage _storage;

  UserProfile? get(String uid) {
    final raw = _storage.profiles.get(uid);
    if (raw == null) return null;
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(UserProfile profile) =>
      _storage.profiles.put(profile.uid, jsonEncode(profile.toJson()));
}
