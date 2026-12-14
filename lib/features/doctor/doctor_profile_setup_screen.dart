import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/error_banner.dart';
import '../../providers/auth_provider.dart';

/// Onboarding form for Doctors to submit credentials for Admin verification.
class DoctorProfileSetupScreen extends StatefulWidget {
  const DoctorProfileSetupScreen({super.key});

  @override
  State<DoctorProfileSetupScreen> createState() =>
      _DoctorProfileSetupScreenState();
}

class _DoctorProfileSetupScreenState extends State<DoctorProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _qualificationController = TextEditingController();
  final _licenseController = TextEditingController();
  final _experienceController = TextEditingController();
  final _feeController = TextEditingController();

  String _selectedSpecialization = AppConstants.specializations.first;
  final Set<String> _selectedLanguages = {'English'};

  @override
  void dispose() {
    _qualificationController.dispose();
    _licenseController.dispose();
    _experienceController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLanguages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one language.')),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    await auth.submitDoctorProfile(
      qualification: _qualificationController.text,
      specialization: _selectedSpecialization,
      licenseNumber: _licenseController.text,
      experienceYears: int.parse(_experienceController.text.trim()),
      languages: _selectedLanguages.toList(),
      fee: double.parse(_feeController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Profile Setup'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: auth.isLoading ? null : () => auth.logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AppCard(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Complete your clinical profile',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Your profile will remain in "pending" status until verified by an Admin.',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                    const SizedBox(height: 18),
                    if (auth.errorMessage != null) ...[
                      ErrorBanner(message: auth.errorMessage!),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _qualificationController,
                      validator: (v) =>
                          Validators.requiredField(v, label: 'Qualification'),
                      decoration: const InputDecoration(
                        labelText: 'Qualification (e.g., M.Phil, MD Psychiatry)',
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedSpecialization,
                      decoration: const InputDecoration(
                        labelText: 'Specialization',
                      ),
                      items: AppConstants.specializations
                          .map(
                            (spec) => DropdownMenuItem(
                              value: spec,
                              child: Text(spec),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedSpecialization = value);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _licenseController,
                      validator: (v) =>
                          Validators.requiredField(v, label: 'Licence number'),
                      decoration: const InputDecoration(
                        labelText: 'Medical / RCI Licence Number',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _experienceController,
                            keyboardType: TextInputType.number,
                            validator: (v) => Validators.positiveInt(
                              v,
                              label: 'Experience',
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Experience (years)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _feeController,
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                                Validators.positiveDouble(v, label: 'Fee'),
                            decoration: const InputDecoration(
                              labelText: 'Session Fee (INR)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Languages Spoken',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppConstants.supportedLanguages.map((lang) {
                        final selected = _selectedLanguages.contains(lang);
                        return FilterChip(
                          label: Text(lang),
                          selected: selected,
                          onSelected: (isSelected) {
                            setState(() {
                              if (isSelected) {
                                _selectedLanguages.add(lang);
                              } else {
                                _selectedLanguages.remove(lang);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: auth.isLoading ? null : _submit,
                      child: auth.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Submit for Verification'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
