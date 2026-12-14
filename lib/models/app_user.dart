import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';

/// Roles supported by the Healer platform.
enum UserRole {
  patient,
  doctor,
  admin;

  String get value => name;

  static UserRole fromString(String? raw) {
    switch (raw) {
      case AppConstants.roleDoctor:
        return UserRole.doctor;
      case AppConstants.roleAdmin:
        return UserRole.admin;
      case AppConstants.rolePatient:
      default:
        return UserRole.patient;
    }
  }
}

/// Represents a user document in the Firestore `users` collection.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
    this.consentShareReport = false,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final DateTime createdAt;
  final bool consentShareReport;

  factory AppUser.fromMap(Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    DateTime parsedDate;
    if (rawCreatedAt is Timestamp) {
      parsedDate = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      parsedDate = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    return AppUser(
      uid: (map['uid'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      role: UserRole.fromString(map['role'] as String?),
      createdAt: parsedDate,
      consentShareReport: (map['consentShareReport'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role.value,
      'createdAt': Timestamp.fromDate(createdAt),
      'consentShareReport': consentShareReport,
    };
  }

  AppUser copyWith({
    String? name,
    String? email,
    UserRole? role,
    bool? consentShareReport,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt,
      consentShareReport: consentShareReport ?? this.consentShareReport,
    );
  }
}
