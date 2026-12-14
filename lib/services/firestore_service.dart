import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/app_user.dart';
import '../models/doctor.dart';

/// Handles Firestore reads and writes for user and doctor documents.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection(AppConstants.usersCollection);

  CollectionReference<Map<String, dynamic>> get _doctorsRef =>
      _db.collection(AppConstants.doctorsCollection);

  Future<void> createUser(AppUser user) async {
    await _usersRef.doc(user.uid).set(user.toMap());
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return AppUser.fromMap(data);
  }

  Future<void> saveDoctorProfile(DoctorProfile profile) async {
    await _doctorsRef.doc(profile.uid).set(profile.toMap());
  }

  Future<DoctorProfile?> getDoctorProfile(String uid) async {
    final doc = await _doctorsRef.doc(uid).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return DoctorProfile.fromMap(data);
  }
}
