import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../models/appointment_model.dart';
import '../../services/app_provider.dart';
import '../../services/database_service.dart';
import '../../widgets/custom_button.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final Appointment appointment;
  const AppointmentDetailScreen({super.key, required this.appointment});

  @override
  State<AppointmentDetailScreen> createState() => _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  late Appointment _appointment;

  @override
  void initState() {
    super.initState();
    _appointment = widget.appointment;
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, yyyy').format(_appointment.dateTime);
    final timeStr = DateFormat('h:mm a').format(_appointment.dateTime);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text('Appointment Details', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.primary)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.onSurface), onPressed: () => Navigator.pop(context)),
        backgroundColor: AppColors.surface.withAlpha(230),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: _appointment.statusColor, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 6, height: 6, decoration: BoxDecoration(color: _appointment.statusTextColor, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(_appointment.statusLabel, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: _appointment.statusTextColor)),
                    ],
                  ),
                ),
                Text('ID: ${_appointment.bookingId}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 20),
            _buildDoctorCard(),
            const SizedBox(height: 16),
            _buildDateTimeCard(dateStr, timeStr),
            const SizedBox(height: 16),
            _buildLocationCard(),
            if (_appointment.notes != null && _appointment.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildNotesCard(),
            ],
            if (_appointment.status == AppointmentStatus.upcoming) ...[
              const SizedBox(height: 16),
              _buildPreparation(),
              const SizedBox(height: 24),
              _buildActions(context),
            ],
            // For cancelled appointments, show a delete option
            if (_appointment.status == AppointmentStatus.cancelled) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _confirmRemove(context),
                icon: const Icon(Icons.delete_outline, size: 16),
                label: Text('Remove from list', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 14)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.outlineVariant),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size(double.infinity, 52),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Container(
            width: 70, height: 70,
            decoration: BoxDecoration(color: AppColors.primaryFixed, borderRadius: BorderRadius.circular(18)),
            child: const Icon(Icons.person, color: AppColors.primary, size: 36),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_appointment.doctorName, style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.3)),
                const SizedBox(height: 2),
                Text(_appointment.doctorSpecialty, style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeCard(String date, String time) {
    return Container(
      decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          _dtCell(Icons.calendar_today, 'Date', date),
          Container(width: 1, height: 56, color: AppColors.outlineVariant.withAlpha(77)),
          _dtCell(Icons.schedule, 'Time', time),
        ],
      ),
    );
  }

  Widget _dtCell(IconData icon, String label, String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: AppColors.primaryFixed, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.inter(fontSize: 10, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w600)),
                Text(value, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.primaryFixed, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.local_hospital_outlined, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_appointment.doctorHospital, style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                Text('Tap for directions', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_outlined, color: AppColors.tertiary, size: 18),
              const SizedBox(width: 8),
              Text('Notes for Doctor', style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
            child: Text('"${_appointment.notes}"', style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant, fontStyle: FontStyle.italic, height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildPreparation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment_late_outlined, color: AppColors.tertiary, size: 18),
              const SizedBox(width: 8),
              Text('Preparation', style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
            ],
          ),
          const SizedBox(height: 12),
          _prepItem('Fast for at least 8 hours before the visit (water is allowed).'),
          const SizedBox(height: 8),
          _prepItem('Bring previous lab reports and vaccination records.'),
          const SizedBox(height: 8),
          _prepItem('Arrive 15 minutes before your scheduled appointment time.'),
        ],
      ),
    );
  }

  Widget _prepItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle, color: AppColors.secondary, size: 16),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant, height: 1.4))),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(51), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: ElevatedButton.icon(
            onPressed: () => _showReschedulePicker(context),
            icon: const Icon(Icons.edit_calendar, color: Colors.white, size: 18),
            label: Text('Reschedule Appointment', style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _confirmCancel(context),
                icon: const Icon(Icons.event_busy, size: 16),
                label: Text('Cancel', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 14)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.outlineVariant),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size(0, 52),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _addToCalendar(context),
                icon: const Icon(Icons.calendar_month, size: 16),
                label: Text('Add to Cal', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryContainer,
                  foregroundColor: AppColors.onSecondaryContainer,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size(0, 52),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showReschedulePicker(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _appointment.dateTime.add(const Duration(days: 1)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_appointment.dateTime),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (pickedTime == null || !mounted) return;

    final newDateTime = DateTime(picked.year, picked.month, picked.day, pickedTime.hour, pickedTime.minute);
    await context.read<AppProvider>().rescheduleAppointment(_appointment.id, newDateTime);

    setState(() {
      _appointment = _appointment.copyWith(dateTime: newDateTime);
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Appointment rescheduled ✓')));
    }
  }

  Future<void> _addToCalendar(BuildContext context) async {
    final dateStr = DateFormat('yyyyMMdd').format(_appointment.dateTime);
    final timeStr = DateFormat('HHmmss').format(_appointment.dateTime);
    final endTime = _appointment.dateTime.add(const Duration(hours: 1));
    final endDateStr = DateFormat('yyyyMMdd').format(endTime);
    final endTimeStr = DateFormat('HHmmss').format(endTime);

    final calUri = Uri.parse(
      'https://www.google.com/calendar/render?action=TEMPLATE'
          '&text=${Uri.encodeComponent("Appointment with ${_appointment.doctorName}")}'
          '&dates=${dateStr}T$timeStr/${endDateStr}T$endTimeStr'
          '&details=${Uri.encodeComponent("Doctor: ${_appointment.doctorName}\nHospital: ${_appointment.doctorHospital}\nBooking ID: ${_appointment.bookingId}")}'
          '&location=${Uri.encodeComponent(_appointment.doctorHospital)}',
    );

    // Use url_launcher
    try {
      final url_launcher = await _launchGoogleCalendar(calUri);
      if (!url_launcher && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open calendar app')));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open calendar app')));
    }
  }

  Future<bool> _launchGoogleCalendar(Uri uri) async {
    // Import url_launcher at the top
    // ignore: depend_on_referenced_packages
    final canLaunch = await canLaunchUrl(uri);
    if (canLaunch) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    }
    return false;
  }

  void _confirmCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Cancel Appointment?', style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        content: Text('Are you sure you want to cancel your appointment with ${_appointment.doctorName}?', style: GoogleFonts.inter(color: AppColors.onSurfaceVariant)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Keep', style: GoogleFonts.manrope(color: AppColors.primary, fontWeight: FontWeight.w700))),
          ElevatedButton(
            onPressed: () {
              context.read<AppProvider>().cancelAppointment(_appointment.id);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Appointment cancelled')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('Cancel Appointment', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Remove Appointment?', style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        content: Text('Remove this cancelled appointment from your list?', style: GoogleFonts.inter(color: AppColors.onSurfaceVariant)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('No', style: GoogleFonts.manrope(color: AppColors.primary, fontWeight: FontWeight.w700))),
          ElevatedButton(
            onPressed: () async {
              await DatabaseService.instance.deleteAppointment(_appointment.id);
              await context.read<AppProvider>().loadData();
              if (mounted) { Navigator.pop(context); Navigator.pop(context); }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('Remove', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}