import 'package:halaqa/utils/app_features.dart';

enum UserRole { admin, teacher }

class AppUser {
  final String id;
  final String name;
  final String username;
  final UserRole role;
  final String? profileImageUrl;
  final List<String> accessibleFeatures;

  AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.role,
    this.profileImageUrl,
    this.accessibleFeatures = const [],
  });

  AppUser copyWith({
    String? name,
    String? profileImageUrl,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      username: username,
      role: role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      accessibleFeatures: accessibleFeatures,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'role': role.name,
      'profileImageUrl': profileImageUrl,
      'accessibleFeatures': accessibleFeatures,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, String documentId) {
    final role = map['role'] == 'admin' ? UserRole.admin : UserRole.teacher;
    List<String> features = [];
    if (map.containsKey('accessibleFeatures') && map['accessibleFeatures'] != null) {
      features = List<String>.from(map['accessibleFeatures']);
      // Fallback if somehow it's empty
      if (features.isEmpty) {
        features = role == UserRole.admin 
            ? AppFeatures.defaultAdminFeatures 
            : AppFeatures.defaultTeacherFeatures;
      }
    } else {
      features = role == UserRole.admin 
          ? AppFeatures.defaultAdminFeatures 
          : AppFeatures.defaultTeacherFeatures;
    }

    // Safeguard: Admins must always have access to User Management
    if (role == UserRole.admin && !features.contains('المستخدمين والصلاحيات')) {
      features.add('المستخدمين والصلاحيات');
    }

    return AppUser(
      id: documentId,
      name: map['name'] ?? '',
      username: map['username'] ?? '',
      role: role,
      profileImageUrl: map['profileImageUrl'],
      accessibleFeatures: features,
    );
  }
}
