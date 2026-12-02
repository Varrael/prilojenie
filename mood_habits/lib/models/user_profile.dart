import 'package:equatable/equatable.dart';

/// Профиль пользователя (хранится локально, привязан к uid из Firebase).
class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    this.avatarPath,
  });

  final String uid;
  final String email;
  final String name;
  final String? avatarPath;

  UserProfile copyWith({String? name, String? avatarPath, bool clearAvatar = false}) {
    return UserProfile(
      uid: uid,
      email: email,
      name: name ?? this.name,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String,
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      avatarPath: json['avatarPath'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'name': name,
        'avatarPath': avatarPath,
      };

  @override
  List<Object?> get props => [uid, email, name, avatarPath];
}
