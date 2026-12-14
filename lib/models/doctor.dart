import '../core/constants/app_constants.dart';

/// Verification lifecycle for a doctor account.
enum VerificationStatus {
  pending,
  approved,
  rejected;

  String get value => name;

  static VerificationStatus fromString(String? raw) {
    switch (raw) {
      case AppConstants.statusApproved:
        return VerificationStatus.approved;
      case AppConstants.statusRejected:
        return VerificationStatus.rejected;
      case AppConstants.statusPending:
      default:
        return VerificationStatus.pending;
    }
  }
}

/// Represents a doctor profile document in the Firestore `doctors` collection.
class DoctorProfile {
  const DoctorProfile({
    required this.uid,
    required this.qualification,
    required this.specialization,
    required this.licenseNumber,
    required this.experienceYears,
    required this.languages,
    required this.fee,
    required this.verificationStatus,
    this.rating = 0.0,
  });

  final String uid;
  final String qualification;
  final String specialization;
  final String licenseNumber;
  final int experienceYears;
  final List<String> languages;
  final double fee;
  final VerificationStatus verificationStatus;
  final double rating;

  factory DoctorProfile.fromMap(Map<String, dynamic> map) {
    final rawLanguages = map['languages'];
    final parsedLanguages = rawLanguages is List
        ? rawLanguages.map((item) => item.toString()).toList()
        : <String>[];

    return DoctorProfile(
      uid: (map['uid'] as String?) ?? '',
      qualification: (map['qualification'] as String?) ?? '',
      specialization: (map['specialization'] as String?) ?? '',
      licenseNumber: (map['licenseNumber'] as String?) ?? '',
      experienceYears: (map['experienceYears'] as num?)?.toInt() ?? 0,
      languages: parsedLanguages,
      fee: (map['fee'] as num?)?.toDouble() ?? 0.0,
      verificationStatus: VerificationStatus.fromString(
        map['verificationStatus'] as String?,
      ),
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'qualification': qualification,
      'specialization': specialization,
      'licenseNumber': licenseNumber,
      'experienceYears': experienceYears,
      'languages': languages,
      'fee': fee,
      'verificationStatus': verificationStatus.value,
      'rating': rating,
    };
  }
}
