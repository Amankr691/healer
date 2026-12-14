import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../models/doctor.dart';
import '../../providers/auth_provider.dart';

/// Shown to doctors whose profile is awaiting Admin verification or was rejected.
class DoctorPendingScreen extends StatelessWidget {
  const DoctorPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final doctor = auth.doctorProfile;
    final isRejected =
        doctor?.verificationStatus == VerificationStatus.rejected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verification Status'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: auth.isLoading ? null : () => auth.logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: isRejected
                        ? AppTheme.errorRed.withValues(alpha: 0.12)
                        : AppTheme.softMint,
                    child: Icon(
                      isRejected
                          ? Icons.cancel_outlined
                          : Icons.hourglass_top_rounded,
                      size: 36,
                      color: isRejected
                          ? AppTheme.errorRed
                          : AppTheme.secondaryTeal,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isRejected
                        ? 'Verification Not Approved'
                        : 'Pending Admin Verification',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isRejected
                        ? 'Your licence verification was rejected by the Admin. Please contact support or verify your credentials.'
                        : 'Thank you for submitting your credentials (${doctor?.licenseNumber ?? ''}). An Admin will review and approve your profile shortly.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed:
                        auth.isLoading ? null : () => auth.refreshProfile(),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Refresh Status'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: auth.isLoading ? null : () => auth.logout(),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign Out'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
