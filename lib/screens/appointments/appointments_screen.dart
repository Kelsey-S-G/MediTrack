import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../models/appointment_model.dart';
import '../../services/app_provider.dart';
import '../doctors/doctor_search_screen.dart';
import 'appointment_detail_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});
  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final all = provider.appointments;
    final upcoming = all.where((a) => a.status == AppointmentStatus.upcoming && a.dateTime.isAfter(DateTime.now())).toList();
    final past = all.where((a) => a.status != AppointmentStatus.upcoming || a.dateTime.isBefore(DateTime.now())).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text('My Appointments', style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 22)),
        centerTitle: false,
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.surface.withAlpha(230),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.onSurfaceVariant,
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.tab,
          labelStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: [
            Tab(text: 'Upcoming (${upcoming.length})'),
            Tab(text: 'Past (${past.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DoctorSearchScreen())),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Book', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _buildList(context, upcoming, isEmpty: 'No upcoming appointments'),
          _buildList(context, past, isEmpty: 'No past appointments'),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, List<Appointment> appointments, {required String isEmpty}) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_available_outlined, size: 64, color: AppColors.outlineVariant),
            const SizedBox(height: 16),
            Text(isEmpty, style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 8),
            Text('Book an appointment with a specialist', style: GoogleFonts.inter(fontSize: 13, color: AppColors.outline)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: appointments.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, i) => _buildCard(context, appointments[i]),
    );
  }

  Widget _buildCard(BuildContext context, Appointment appt) {
    final dateStr = DateFormat('EEE, MMM d').format(appt.dateTime);
    final timeStr = DateFormat('h:mm a').format(appt.dateTime);

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AppointmentDetailScreen(appointment: appt))),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(13), blurRadius: 20, offset: const Offset(0, 6))],
        ),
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
                      Text(appt.doctorName, style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
                      Text(appt.doctorSpecialty, style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(appt.doctorHospital, style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: appt.statusColor, borderRadius: BorderRadius.circular(10)),
                  child: Text(appt.statusLabel, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: appt.statusTextColor)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  const Icon(Icons.event_outlined, color: AppColors.primary, size: 16),
                  const SizedBox(width: 6),
                  Text(dateStr, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                  const Spacer(),
                  Container(width: 1, height: 14, color: AppColors.outlineVariant),
                  const Spacer(),
                  const Icon(Icons.schedule, color: AppColors.primary, size: 16),
                  const SizedBox(width: 6),
                  Text(timeStr, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
