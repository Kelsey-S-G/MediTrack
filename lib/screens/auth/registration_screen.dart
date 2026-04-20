import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/patient_model.dart';
import '../../services/app_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/section_header.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _emergencyCtrl = TextEditingController();

  String _gender = 'Male';
  String _bloodGroup = 'O+';
  bool _isLoading = false;
  int _currentStep = 0;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void dispose() {
    _firstNameCtrl.dispose(); _lastNameCtrl.dispose(); _phoneCtrl.dispose();
    _emailCtrl.dispose(); _dobCtrl.dispose(); _emergencyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1920),
      lastDate: DateTime.now().subtract(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      _dobCtrl.text = '${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year}';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final patient = Patient(
        id: const Uuid().v4(),
        firstName: _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim(),
        phoneNumber: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        dateOfBirth: _dobCtrl.text.trim(),
        gender: _gender,
        bloodGroup: _bloodGroup,
        emergencyContact: _emergencyCtrl.text.trim(),
        createdAt: DateTime.now(),
      );
      await context.read<AppProvider>().registerPatient(patient);
      // AppEntry watches hasPatient and will automatically navigate to MainShell
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildStepIndicator(),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      if (_currentStep == 0) _buildStep1(),
                      if (_currentStep == 1) _buildStep2(),
                      const SizedBox(height: 32),
                      _buildButtons(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.health_and_safety, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MediTrack', style: GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.5)),
              Text('Create your health profile', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _stepDot(0, 'Personal'),
          Expanded(child: Container(height: 2, color: _currentStep >= 1 ? AppColors.primary : AppColors.outlineVariant)),
          _stepDot(1, 'Medical'),
        ],
      ),
    );
  }

  Widget _stepDot(int step, String label) {
    final isActive = _currentStep >= step;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isActive && _currentStep > step
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : Text('${step + 1}', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: isActive ? Colors.white : AppColors.onSurfaceVariant, fontSize: 14)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: isActive ? AppColors.primary : AppColors.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Personal Information', style: GoogleFonts.manrope(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        const SizedBox(height: 4),
        Text('Let\'s get to know you better', style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(child: _field(_firstNameCtrl, 'First Name', Icons.person_outline, required: true)),
            const SizedBox(width: 12),
            Expanded(child: _field(_lastNameCtrl, 'Last Name', Icons.person_outline, required: true)),
          ],
        ),
        const SizedBox(height: 16),
        _field(_phoneCtrl, 'Phone Number', Icons.phone_outlined,
          inputType: TextInputType.phone, hint: '+233 XX XXX XXXX', required: true,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]'))]),
        const SizedBox(height: 16),
        _field(_emailCtrl, 'Email Address', Icons.email_outlined, inputType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _pickDate,
          child: AbsorbPointer(
            child: _field(_dobCtrl, 'Date of Birth', Icons.cake_outlined, hint: 'DD/MM/YYYY', required: true),
          ),
        ),
        const SizedBox(height: 16),
        _label('Gender'),
        const SizedBox(height: 8),
        _chipSelector(_genders, _gender, (v) => setState(() => _gender = v)),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Medical Information', style: GoogleFonts.manrope(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        const SizedBox(height: 4),
        Text('Help us keep you safe', style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 28),
        _label('Blood Group'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _bloodGroups.map((bg) {
            final sel = _bloodGroup == bg;
            return GestureDetector(
              onTap: () => setState(() => _bloodGroup = bg),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: sel ? AppColors.primary : AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                  border: sel ? null : Border.all(color: AppColors.outlineVariant),
                ),
                child: Text(bg, style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: sel ? Colors.white : AppColors.onSurface, fontSize: 14)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        _field(_emergencyCtrl, 'Emergency Contact', Icons.emergency_outlined,
          inputType: TextInputType.phone, hint: 'Phone number of emergency contact',
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]'))]),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.tertiaryFixed.withAlpha(128),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.tertiaryFixed),
          ),
          child: Row(
            children: [
              const Icon(Icons.shield_outlined, color: AppColors.tertiary, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text('Your medical data is stored securely on your device and never shared without your consent.', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onTertiaryFixed))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildButtons() {
    return Column(
      children: [
        if (_currentStep == 0)
          PrimaryButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) setState(() => _currentStep = 1);
            },
            label: 'Continue',
            icon: Icons.arrow_forward,
          )
        else
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _currentStep = 0),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.outlineVariant),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text('Back', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  onPressed: _isLoading ? null : _submit,
                  label: _isLoading ? 'Creating...' : 'Create Profile',
                  icon: Icons.check,
                  isLoading: _isLoading,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, {
    TextInputType inputType = TextInputType.text,
    String? hint,
    bool required = false,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: inputType,
      inputFormatters: inputFormatters,
      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        labelStyle: GoogleFonts.inter(color: AppColors.onSurfaceVariant, fontSize: 14),
      ),
      validator: required ? (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null : null,
    );
  }

  Widget _label(String text) => Text(text, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant, letterSpacing: 0.5));

  Widget _chipSelector(List<String> options, String selected, void Function(String) onSelect) {
    return Wrap(
      spacing: 8,
      children: options.map((o) {
        final sel = selected == o;
        return GestureDetector(
          onTap: () => onSelect(o),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: sel ? AppColors.primary : AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(o, style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: sel ? Colors.white : AppColors.onSurface, fontSize: 13)),
          ),
        );
      }).toList(),
    );
  }
}
