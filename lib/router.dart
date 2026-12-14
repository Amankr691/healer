import 'package:go_router/go_router.dart';
import 'features/admin/admin_home_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/signup_screen.dart';
import 'features/auth/splash_screen.dart';
import 'features/doctor/doctor_home_screen.dart';
import 'features/doctor/doctor_pending_screen.dart';
import 'features/doctor/doctor_profile_setup_screen.dart';
import 'features/patient/patient_home_screen.dart';
import 'models/app_user.dart';
import 'models/doctor.dart';
import 'providers/auth_provider.dart';

/// Builds the app router with automatic auth & role-based redirects.
GoRouter createAppRouter(AuthProvider authProvider) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final location = state.matchedLocation;

      // 1. Wait on splash while Firebase checks for a persisted login session.
      if (authProvider.isInitializing) {
        return location == '/splash' ? null : '/splash';
      }

      // 2. Unauthenticated users can only visit login or signup.
      if (!authProvider.isAuthenticated) {
        final onAuthRoute = location == '/login' || location == '/signup';
        return onAuthRoute ? null : '/login';
      }

      // 3. Authenticated users are routed strictly to their role's destination.
      final targetRoute = _homeRouteFor(authProvider);
      if (location != targetRoute) {
        return targetRoute;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/patient/home',
        builder: (context, state) => const PatientHomeScreen(),
      ),
      GoRoute(
        path: '/doctor/profile-setup',
        builder: (context, state) => const DoctorProfileSetupScreen(),
      ),
      GoRoute(
        path: '/doctor/pending',
        builder: (context, state) => const DoctorPendingScreen(),
      ),
      GoRoute(
        path: '/doctor/home',
        builder: (context, state) => const DoctorHomeScreen(),
      ),
      GoRoute(
        path: '/admin/home',
        builder: (context, state) => const AdminHomeScreen(),
      ),
    ],
  );
}

String _homeRouteFor(AuthProvider auth) {
  final user = auth.currentUser;
  if (user == null) return '/login';

  switch (user.role) {
    case UserRole.admin:
      return '/admin/home';
    case UserRole.patient:
      return '/patient/home';
    case UserRole.doctor:
      final doctor = auth.doctorProfile;
      if (doctor == null) {
        return '/doctor/profile-setup';
      }
      if (doctor.verificationStatus != VerificationStatus.approved) {
        return '/doctor/pending';
      }
      return '/doctor/home';
  }
}
