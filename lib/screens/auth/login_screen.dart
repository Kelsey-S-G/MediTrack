import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../services/app_provider.dart';
import '../../widgets/custom_button.dart';
import 'registration_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your phone number')));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      await provider.loadData();
      if (provider.hasPatient) {
        // Successfully loaded — AppEntry will redirect to MainShell
        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No account found. Please register.')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.onSurface), onPressed: () => Navigator.pop(context)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text('Welcome Back', style: GoogleFonts.manrope(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
              const SizedBox(height: 8),
              Text('Log in to access your health profile', style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurfaceVariant)),
              const SizedBox(height: 40),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '+233 XX XXX XXXX',
                  prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.primary, size: 20),
                  labelStyle: GoogleFonts.inter(color: AppColors.onSurfaceVariant, fontSize: 14),
                ),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                onPressed: _isLoading ? null : _login,
                label: _isLoading ? 'Logging in...' : 'Login',
                icon: Icons.login,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RegistrationScreen())),
                  child: RichText(
                    text: TextSpan(
                      text: "Don't have an account? ",
                      style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant),
                      children: [TextSpan(text: 'Register', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary))],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}