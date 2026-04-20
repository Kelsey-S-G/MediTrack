// lib/screens/auth/registration_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../services/app_provider.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _firstNameCtrl      = TextEditingController();
  final _lastNameCtrl       = TextEditingController();
  final _phoneCtrl          = TextEditingController(text: '+233 ');
  final _emailCtrl          = TextEditingController();
  final _passCtrl           = TextEditingController();
  final _confirmPassCtrl    = TextEditingController();
  final _dobCtrl            = TextEditingController();
  final _emergencyCtrl      = TextEditingController(text: '+233 ');

  String _gender      = 'Male';
  String _bloodGroup  = 'O+';

  int  _currentStep      = 0;
  bool _isLoading        = false;
  bool _obscurePassword  = true;
  bool _obscureConfirm   = true;

  final List<String> _genders     = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroups = ['A+','A-','B+','B-','AB+','AB-','O+','O-'];

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _dobCtrl.dispose();
    _emergencyCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Submit
  // ---------------------------------------------------------------------------
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      await context.read<AppProvider>().registerPatient(
            firstName:        _firstNameCtrl.text.trim(),
            lastName:         _lastNameCtrl.text.trim(),
            email:            _emailCtrl.text.trim(),
            password:         _passCtrl.text,
            phoneNumber:      Validators.normalisePhone(_phoneCtrl.text),
            dateOfBirth:      _dobCtrl.text.trim(),
            gender:           _gender,
            bloodGroup:       _bloodGroup,
            emergencyContact: Validators.normalisePhone(_emergencyCtrl.text),
          );
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Registration failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
  }

  // ---------------------------------------------------------------------------
  // Date picker
  // ---------------------------------------------------------------------------
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25, now.month, now.day),
      firstDate:   DateTime(1900),
      lastDate:    now,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      _dobCtrl.text =
          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
      // Re-validate so the error clears immediately.
      _formKey.currentState?.validate();
    }
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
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
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      if (_currentStep == 0) _buildStep1() else _buildStep2(),
                      const SizedBox(height: 32),
                      _buildButtons(),
                      const SizedBox(height: 24),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Text('Create Account',
              style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface)),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          _stepDot(0, 'Personal'),
          Expanded(child: Container(height: 2, color: AppColors.outlineVariant)),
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
          duration: const Duration(milliseconds: 250),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isActive && _currentStep > step
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : Text('${step + 1}',
                    style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        color: isActive
                            ? Colors.white
                            : AppColors.onSurfaceVariant,
                        fontSize: 14)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.primary : AppColors.onSurfaceVariant)),
      ],
    );
  }

  // ---------- Step 1: Personal info + credentials --------------------------
  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Personal Information',
            style: GoogleFonts.manrope(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface)),
        const SizedBox(height: 4),
        Text("Let's get to know you better",
            style: GoogleFonts.inter(
                fontSize: 14, color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 28),

        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _firstNameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration('First Name', Icons.person_outline),
                validator: (v) => Validators.name(v, field: 'First name'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _lastNameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration('Last Name', Icons.person_outline),
                validator: (v) => Validators.name(v, field: 'Last name'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
            LengthLimitingTextInputFormatter(18),
          ],
          decoration: _decoration(
              'Phone Number', Icons.phone_outlined,
              hint: '+233 24 123 4567'),
          validator: Validators.ghanaPhone,
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          decoration: _decoration(
              'Email Address', Icons.email_outlined,
              hint: 'you@gmail.com'),
          validator: Validators.email,
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: _passCtrl,
          obscureText: _obscurePassword,
          decoration: _decoration(
            'Password',
            Icons.lock_outline,
            hint: 'Min 8 chars, upper + lower + number',
            suffix: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.onSurfaceVariant,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          validator: Validators.password,
          onChanged: (_) {
            // Trigger re-validation of the confirm field when password changes.
            if (_confirmPassCtrl.text.isNotEmpty) {
              _formKey.currentState?.validate();
            }
          },
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: _confirmPassCtrl,
          obscureText: _obscureConfirm,
          decoration: _decoration(
            'Confirm Password',
            Icons.lock_outline,
            suffix: IconButton(
              icon: Icon(
                _obscureConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.onSurfaceVariant,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
          validator: (v) => Validators.confirmPassword(v, _passCtrl.text),
        ),
        const SizedBox(height: 16),

        GestureDetector(
          onTap: _pickDate,
          child: AbsorbPointer(
            child: TextFormField(
              controller: _dobCtrl,
              decoration: _decoration(
                  'Date of Birth', Icons.cake_outlined,
                  hint: 'DD/MM/YYYY'),
              validator: Validators.dateOfBirth,
            ),
          ),
        ),
        const SizedBox(height: 20),

        _label('Gender'),
        const SizedBox(height: 8),
        _chipSelector(_genders, _gender, (v) => setState(() => _gender = v)),
      ],
    );
  }

  // ---------- Step 2: Medical info -----------------------------------------
  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Medical Information',
            style: GoogleFonts.manrope(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface)),
        const SizedBox(height: 4),
        Text('Help us keep you safe',
            style: GoogleFonts.inter(
                fontSize: 14, color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 28),

        _label('Blood Group'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _bloodGroups.map((bg) {
            final sel = _bloodGroup == bg;
            return GestureDetector(
              onTap: () => setState(() => _bloodGroup = bg),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: sel
                      ? AppColors.primary
                      : AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                  border: sel
                      ? null
                      : Border.all(color: AppColors.outlineVariant),
                ),
                child: Text(bg,
                    style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        color: sel ? Colors.white : AppColors.onSurface,
                        fontSize: 14)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),

        TextFormField(
          controller: _emergencyCtrl,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
            LengthLimitingTextInputFormatter(18),
          ],
          decoration: _decoration(
              'Emergency Contact', Icons.emergency_outlined,
              hint: '+233 24 123 4567'),
          validator: (v) =>
              Validators.ghanaPhone(v, field: 'Emergency contact'),
        ),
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
              const Icon(Icons.shield_outlined,
                  color: AppColors.tertiary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Your medical data is stored securely and is never shared without your consent.',
                  style: GoogleFonts.inter(
                      fontSize: 12, color: AppColors.onTertiaryFixed),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- Buttons ------------------------------------------------------
  Widget _buildButtons() {
    if (_currentStep == 0) {
      return PrimaryButton(
        onPressed: () {
          FocusScope.of(context).unfocus();
          if (_formKey.currentState?.validate() ?? false) {
            setState(() => _currentStep = 1);
          }
        },
        label: 'Continue',
        icon: Icons.arrow_forward,
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isLoading
                ? null
                : () => setState(() => _currentStep = 0),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.outlineVariant),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text('Back',
                style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceVariant)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: PrimaryButton(
            onPressed: _isLoading ? null : _submit,
            label: _isLoading ? 'Creating...' : 'Create Account',
            icon: Icons.check,
            isLoading: _isLoading,
          ),
        ),
      ],
    );
  }

  // ---------- Helpers ------------------------------------------------------
  InputDecoration _decoration(String label, IconData icon,
      {String? hint, Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      suffixIcon: suffix,
      labelStyle: GoogleFonts.inter(
          color: AppColors.onSurfaceVariant, fontSize: 14),
    );
  }

  Widget _label(String text) => Text(text,
      style: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurfaceVariant));

  Widget _chipSelector(
      List<String> options, String current, ValueChanged<String> onSelect) {
    return Wrap(
      spacing: 8,
      children: options.map((o) {
        final sel = current == o;
        return GestureDetector(
          onTap: () => onSelect(o),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: sel ? AppColors.primary : AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
              border:
                  sel ? null : Border.all(color: AppColors.outlineVariant),
            ),
            child: Text(o,
                style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w700,
                    color: sel ? Colors.white : AppColors.onSurface,
                    fontSize: 14)),
          ),
        );
      }).toList(),
    );
  }
}
