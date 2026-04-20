import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/patient_model.dart';
import '../../services/app_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final patient = provider.patient;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.primary, AppColors.primaryContainer]),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(color: Colors.white.withAlpha(51), shape: BoxShape.circle),
                        child: Center(child: Text(patient?.initials ?? 'U', style: GoogleFonts.manrope(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white))),
                      ),
                      const SizedBox(height: 12),
                      Text(patient?.fullName ?? 'User', style: GoogleFonts.manrope(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                      Text(patient?.email ?? '', style: GoogleFonts.inter(fontSize: 13, color: Colors.white.withAlpha(204))),
                    ],
                  ),
                ),
              ),
            ),
            automaticallyImplyLeading: false,
            title: Text('Profile', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: Colors.white)),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(delegate: SliverChildListDelegate([
              _buildStatsRow(provider),
              const SizedBox(height: 20),
              _buildSection('Contact & Personal Info', [
                _buildEditableTile(context, Icons.phone_outlined, 'Phone', patient?.phoneNumber ?? 'N/A', AppColors.primary,
                    onEdit: () => _editField(context, provider, patient, 'phone')),
                _buildEditableTile(context, Icons.email_outlined, 'Email', patient?.email ?? 'N/A', AppColors.tertiary,
                    onEdit: () => _editField(context, provider, patient, 'email')),
                _buildEditableTile(context, Icons.person_outline, 'Name', patient?.fullName ?? 'N/A', AppColors.secondary,
                    onEdit: () => _editField(context, provider, patient, 'name')),
              ]),
              const SizedBox(height: 16),
              _buildSection('Health Info', [
                _buildEditableTile(context, Icons.bloodtype_outlined, 'Blood Group', patient?.bloodGroup ?? 'N/A', AppColors.error,
                    onEdit: () => _editField(context, provider, patient, 'bloodGroup')),
                _buildEditableTile(context, Icons.person_outline, 'Gender', patient?.gender ?? 'N/A', AppColors.primary,
                    onEdit: () => _editField(context, provider, patient, 'gender')),
                _buildEditableTile(context, Icons.cake_outlined, 'Date of Birth', patient?.dateOfBirth ?? 'N/A', AppColors.tertiary,
                    onEdit: () => _editField(context, provider, patient, 'dob')),
                _buildEditableTile(context, Icons.emergency_outlined, 'Emergency Contact', patient?.emergencyContact ?? 'N/A', AppColors.secondary,
                    onEdit: () => _editField(context, provider, patient, 'emergency')),
              ]),
              const SizedBox(height: 16),
              // Logout Button
              Container(
                decoration: BoxDecoration(
                  color: AppColors.errorContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.error),
                  title: Text('Logout', style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.error)),
                  onTap: () => _confirmLogout(context, provider),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
              const SizedBox(height: 100),
            ])),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(AppProvider provider) {
    return Row(
      children: [
        _statCard('${provider.upcomingAppointments.length}', 'Appointments', AppColors.primaryFixed, AppColors.primary),
        const SizedBox(width: 12),
        _statCard('${provider.activeMedications.length}', 'Medications', AppColors.secondaryContainer, AppColors.secondary),
        const SizedBox(width: 12),
        _statCard('${provider.healthScore.toInt()}', 'Health Score', AppColors.tertiaryFixed, AppColors.tertiary),
      ],
    );
  }

  Widget _statCard(String value, String label, Color bg, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(value, style: GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.inter(fontSize: 10, color: color.withAlpha(179), fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(20)),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildEditableTile(BuildContext context, IconData icon, String label, String value, Color color, {required VoidCallback onEdit}) {
    return InkWell(
      onTap: onEdit,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: color.withAlpha(26), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.inter(fontSize: 11, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w500)),
                Text(value, style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
              ],
            )),
            const Icon(Icons.edit_outlined, color: AppColors.outlineVariant, size: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _editField(BuildContext context, AppProvider provider, Patient? patient, String field) async {
    if (patient == null) return;
    final ctrl = TextEditingController();

    String title = '';
    String hint = '';

    switch (field) {
      case 'phone':
        title = 'Edit Phone Number';
        hint = patient.phoneNumber;
        ctrl.text = patient.phoneNumber;
        break;
      case 'email':
        title = 'Edit Email';
        hint = patient.email;
        ctrl.text = patient.email;
        break;
      case 'name':
        title = 'Edit Name';
        hint = patient.fullName;
        ctrl.text = patient.firstName;
        break;
      case 'bloodGroup':
        title = 'Edit Blood Group';
        hint = patient.bloodGroup;
        ctrl.text = patient.bloodGroup;
        break;
      case 'gender':
        title = 'Edit Gender';
        hint = patient.gender;
        ctrl.text = patient.gender;
        break;
      case 'dob':
        title = 'Edit Date of Birth';
        hint = patient.dateOfBirth;
        ctrl.text = patient.dateOfBirth;
        break;
      case 'emergency':
        title = 'Edit Emergency Contact';
        hint = patient.emergencyContact;
        ctrl.text = patient.emergencyContact;
        break;
    }

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
          decoration: InputDecoration(hintText: hint, labelStyle: GoogleFonts.inter(color: AppColors.onSurfaceVariant)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.manrope(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w700))),
          ElevatedButton(
            onPressed: () async {
              final value = ctrl.text.trim();
              if (value.isEmpty) return;
              Patient updated;
              switch (field) {
                case 'phone': updated = patient.copyWith(phoneNumber: value); break;
                case 'email': updated = patient.copyWith(email: value); break;
                case 'name': updated = patient.copyWith(firstName: value); break;
                case 'bloodGroup': updated = patient.copyWith(bloodGroup: value); break;
                case 'gender': updated = patient.copyWith(gender: value); break;
                case 'dob': updated = patient.copyWith(dateOfBirth: value); break;
                case 'emergency': updated = patient.copyWith(emergencyContact: value); break;
                default: return;
              }
              await provider.updatePatient(updated);
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('Save', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Logout?', style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        content: Text('Are you sure you want to log out?', style: GoogleFonts.inter(color: AppColors.onSurfaceVariant)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.manrope(color: AppColors.primary, fontWeight: FontWeight.w700))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              provider.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('Logout', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}