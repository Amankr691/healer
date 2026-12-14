import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../models/doctor.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Holds authentication state, persisted user profile, and doctor verification status.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthService? authService,
    FirestoreService? firestoreService,
  })  : _authService = authService ?? AuthService(),
        _firestoreService = firestoreService ?? FirestoreService() {
    _authSubscription = _authService.authStateChanges.listen(_onAuthChanged);
  }

  final AuthService _authService;
  final FirestoreService _firestoreService;
  StreamSubscription<User?>? _authSubscription;

  bool _isInitializing = true;
  bool _isLoading = false;
  bool _isSigningUp = false;
  String? _errorMessage;
  AppUser? _currentUser;
  DoctorProfile? _doctorProfile;

  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  AppUser? get currentUser => _currentUser;
  DoctorProfile? get doctorProfile => _doctorProfile;
  bool get isAuthenticated => _currentUser != null;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Called automatically on startup (session persistence) and whenever auth changes.
  Future<void> _onAuthChanged(User? firebaseUser) async {
    // During signup, signUp() creates the Firestore user doc immediately after
    // FirebaseAuth user creation, so we let signUp() finish loading the profile.
    if (_isSigningUp) return;

    if (firebaseUser == null) {
      _currentUser = null;
      _doctorProfile = null;
      _isInitializing = false;
      notifyListeners();
      return;
    }

    await _loadUserAndDoctorProfile(firebaseUser.uid);
    _isInitializing = false;
    notifyListeners();
  }

  Future<void> _loadUserAndDoctorProfile(String uid) async {
    try {
      _currentUser = await _firestoreService.getUser(uid);
      if (_currentUser?.role == UserRole.doctor) {
        _doctorProfile = await _firestoreService.getDoctorProfile(uid);
      } else {
        _doctorProfile = null;
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Could not load your profile. Please check your connection.';
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid != null) {
        await _loadUserAndDoctorProfile(uid);
        if (_currentUser == null) {
          _errorMessage = 'User profile not found in database.';
          await _authService.signOut();
          return false;
        }
      }
      return true;
    } catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _isSigningUp = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        _errorMessage = 'Failed to create user account.';
        return false;
      }

      final newUser = AppUser(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        role: role,
        createdAt: DateTime.now(),
        consentShareReport: false,
      );

      await _firestoreService.createUser(newUser);
      _currentUser = newUser;
      _doctorProfile = null;
      return true;
    } catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      return false;
    } finally {
      _isSigningUp = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Saves a doctor's qualification/licence form with status = 'pending'.
  Future<bool> submitDoctorProfile({
    required String qualification,
    required String specialization,
    required String licenseNumber,
    required int experienceYears,
    required List<String> languages,
    required double fee,
  }) async {
    final user = _currentUser;
    if (user == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final profile = DoctorProfile(
        uid: user.uid,
        qualification: qualification.trim(),
        specialization: specialization.trim(),
        licenseNumber: licenseNumber.trim(),
        experienceYears: experienceYears,
        languages: languages,
        fee: fee,
        verificationStatus: VerificationStatus.pending,
      );
      await _firestoreService.saveDoctorProfile(profile);
      _doctorProfile = profile;
      return true;
    } catch (e) {
      _errorMessage = 'Could not save doctor profile. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refreshes the user and doctor verification status from Firestore.
  Future<void> refreshProfile() async {
    final uid = _currentUser?.uid ?? _authService.currentUser?.uid;
    if (uid == null) return;

    _isLoading = true;
    notifyListeners();
    await _loadUserAndDoctorProfile(uid);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signOut();
      _currentUser = null;
      _doctorProfile = null;
    } catch (e) {
      _errorMessage = 'Failed to sign out. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
