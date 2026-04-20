import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../services/app_provider.dart';
import '../../models/appointment_model.dart';
import '../../models/medication_model.dart';
import '../../widgets/section_header.dart';
import '../appointments/appointment_detail_screen.dart';
import '../appointments/appointments_screen.dart';
import '../doctors/doctor_search_screen.dart';
import '../medications/medication_list_screen.dart';
import '../main_shell.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final patient = provider.patient;
    final upcoming = provider.upcomingAppointments;
    final activeMeds = provider.activeMedications;
    final score = provider.healthScore;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        onRefresh: () => provider.loadData(),
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context, patient?.firstName ?? 'User'),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildGreeting(patient?.firstName ?? 'User'),
                  const SizedBox(height: 20),
                  _buildQuickActions(context),
                  const SizedBox(height: 28),
                  SectionHeader(
                    title: 'Next Appointment',
                    actionLabel: 'View all',
                    onAction: () {
                      final shell = context.findAncestorStateOfType<MainShellState>();
                      shell?.switchTab(1);
                    },
                  ),
                  const SizedBox(height: 12),
                  upcoming.isEmpty ? _buildNoAppointment(context) : _buildAppointmentCard(context, upcoming.first),
                  const SizedBox(height: 28),
                  SectionHeader(
                    title: 'Medication Reminders',
                    actionLabel: 'Manage',
                    onAction: () {
                      final shell = context.findAncestorStateOfType<MainShellState>();
                      shell?.switchTab(2);
                    },
                  ),
                  const SizedBox(height: 12),
                  ...activeMeds.take(3).map((m) => _buildMedCard(context, m, provider)),
                  if (activeMeds.isEmpty) _buildNoMeds(context),
                  const SizedBox(height: 28),
                  _buildHealthScore(score),
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, String name) {
    return SliverAppBar(
      floating: true,
      backgroundColor: AppColors.surface.withAlpha(230),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.health_and_safety, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Text('MediTrack', style: GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.5)),
        ],
      ),
      centerTitle: false,
      actions: [
        IconButton(
          icon: Stack(
            children: [
              const Icon(Icons.notifications_outlined, color: AppColors.onSurface),
              Positioned(
                right: 0, top: 0,
                child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle)),
              ),
            ],
          ),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No new notifications')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildGreeting(String name) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$greeting, $name ', style: GoogleFonts.manrope(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.onSurface, letterSpacing: -0.5)),
        const SizedBox(height: 4),
        Text('Your health is looking steady today.', style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _quickAction(
          label: 'Book Appointment',
          icon: Icons.calendar_month,
          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
          textColor: Colors.white,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DoctorSearchScreen())),
        )),
        const SizedBox(width: 12),
        Expanded(child: _quickAction(
          label: 'Search Doctors',
          icon: Icons.person_search_outlined,
          bgColor: AppColors.surfaceContainerLowest,
          textColor: AppColors.primary,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DoctorSearchScreen())),
        )),
      ],
    );
  }

  Widget _quickAction({required String label, required IconData icon, LinearGradient? gradient, Color? bgColor, required Color textColor, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: gradient != null
              ? [BoxShadow(color: AppColors.primary.withAlpha(38), blurRadius: 20, offset: const Offset(0, 6))]
              : [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: textColor, size: 28),
            const SizedBox(height: 12),
            Text(label, style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(BuildContext context, Appointment appt) {
    final dateStr = DateFormat('EEE, MMM d').format(appt.dateTime);
    final timeStr = DateFormat('h:mm a').format(appt.dateTime);
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AppointmentDetailScreen(appointment: appt))),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(15), blurRadius: 24, offset: const Offset(0, 8))],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(color: AppColors.primaryFixed, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.person, color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(appt.doctorName, style: GoogleFonts.manrope(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
                      Text(appt.doctorSpecialty, style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: AppColors.secondaryContainer, borderRadius: BorderRadius.circular(10)),
                  child: Text('Upcoming', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.onSecondaryContainer)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  _apptDetail(Icons.event_outlined, 'DATE', dateStr),
                  Container(width: 1, height: 32, color: AppColors.outlineVariant.withAlpha(128)),
                  _apptDetail(Icons.schedule_outlined, 'TIME', timeStr),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _apptDetail(IconData icon, String label, String value) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 0.8)),
              Text(value, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedCard(BuildContext context, Medication med, AppProvider provider) {
    final isLow = med.isLowStock;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border(left: BorderSide(color: isLow ? AppColors.error : AppColors.secondary, width: 3)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 12, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: isLow ? AppColors.errorContainer : AppColors.tertiaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.medication_liquid, color: isLow ? AppColors.error : AppColors.tertiary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(med.name, style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: isLow ? AppColors.errorContainer : AppColors.tertiaryFixed, borderRadius: BorderRadius.circular(8)),
                      child: Text(isLow ? 'Low Stock' : 'NEXT: ${med.nextDoseTime}', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: isLow ? AppColors.onErrorContainer : AppColors.onTertiaryFixed)),
                    ),
                  ],
                ),
                Text('${med.dosage} • ${med.formLabel}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              if (med.scheduleTimes.isNotEmpty) {
                provider.markMedicationTaken(med.id, 0);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${med.name} marked as taken ✓'), duration: const Duration(seconds: 2)));
              }
            },
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: med.scheduleTimes.isNotEmpty && med.scheduleTimes.first.taken ? AppColors.secondaryContainer : AppColors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                med.scheduleTimes.isNotEmpty && med.scheduleTimes.first.taken ? Icons.check : Icons.circle_outlined,
                color: med.scheduleTimes.isNotEmpty && med.scheduleTimes.first.taken ? AppColors.onSecondaryContainer : AppColors.onSurfaceVariant,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoAppointment(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          const Icon(Icons.event_available_outlined, color: AppColors.primary, size: 48),
          const SizedBox(height: 12),
          Text('No upcoming appointments', style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
          const SizedBox(height: 4),
          Text('Book your next appointment with a specialist', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DoctorSearchScreen())),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('Find a Doctor', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildNoMeds(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Icon(Icons.medication_outlined, color: AppColors.onSurfaceVariant, size: 32),
          const SizedBox(width: 12),
          Expanded(child: Text('No medications scheduled. Add medications to get reminders.', style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant))),
        ],
      ),
    );
  }

  Widget _buildHealthScore(double score) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.primary, AppColors.primaryContainer]),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(51), blurRadius: 32, offset: const Offset(0, 12))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Health Score', style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('Last update: Today', style: GoogleFonts.inter(fontSize: 11, color: Colors.white.withAlpha(179))),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(score.toInt().toString(), style: GoogleFonts.manrope(fontSize: 48, fontWeight: FontWeight.w800, color: Colors.white, height: 1)),
                    Text('/100', style: GoogleFonts.inter(fontSize: 14, color: Colors.white.withAlpha(179))),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: score / 100,
                    backgroundColor: Colors.white.withAlpha(51),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            children: [
              const Icon(Icons.trending_up, color: Colors.white, size: 32),
              const SizedBox(height: 4),
              Text('${score >= 80 ? '+' : ''}${(score - 80).toInt()}%', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}