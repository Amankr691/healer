/// Application-wide constants for Firestore collections, roles, and statuses.
class AppConstants {
  AppConstants._();

  static const String appName = 'Healer';
  static const String appTagline = 'Your calm space for mental wellness';

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String doctorsCollection = 'doctors';
  static const String assessmentsCollection = 'assessments';
  static const String moodLogsCollection = 'mood_logs';
  static const String gameResultsCollection = 'game_results';
  static const String appointmentsCollection = 'appointments';
  static const String paymentsCollection = 'payments';
  static const String reviewsCollection = 'reviews';

  // User roles
  static const String rolePatient = 'patient';
  static const String roleDoctor = 'doctor';
  static const String roleAdmin = 'admin';

  // Doctor verification statuses
  static const String statusPending = 'pending';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';

  // Common clinical specializations and languages for Doctor onboarding
  static const List<String> specializations = [
    'Clinical Psychologist',
    'Psychiatrist',
    'Counselling Psychologist',
    'Child & Adolescent Therapist',
    'Stress & Anxiety Specialist',
  ];

  static const List<String> supportedLanguages = [
    'English',
    'Hindi',
    'Marathi',
    'Tamil',
    'Telugu',
    'Bengali',
  ];
}
