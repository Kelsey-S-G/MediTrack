import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import 'registration_screen.dart';
import 'login_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryContainer],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(77), blurRadius: 32, offset: const Offset(0, 12))],
                ),
                child: const Icon(Icons.health_and_safety, color: Colors.white, size: 64),
              ),
              const SizedBox(height: 32),
              Text('MediTrack', style: GoogleFonts.manrope(fontSize: 42, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -1.5)),
              const SizedBox(height: 8),
              Text('Your Health, Your Hands', style: GoogleFonts.inter(fontSize: 16, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w500)),
              const Spacer(flex: 2),
              PrimaryButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                label: 'Login',
                icon: Icons.login,
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrationScreen())),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size(double.infinity, 56),
                ),
                child: Text('Register', style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ),
              const SizedBox(height: 32),
              Text('Made for Ghana ', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant.withAlpha(128))),
            ],
          ),
        ),
      ),
    );
  }
}