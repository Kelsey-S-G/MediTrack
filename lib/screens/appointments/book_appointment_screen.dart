import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../models/doctor_model.dart';
import '../../services/app_provider.dart';
import '../../widgets/custom_button.dart';

class BookAppointmentScreen extends StatefulWidget {
  final Doctor doctor;
  const BookAppointmentScreen({super.key, required this.doctor});
  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedTime = '';
  final _notesCtrl = TextEditingController();
  bool _isLoading = false;

  List<DateTime> get _calendarDates {
    final today = DateTime.now();
    return List.generate(14, (i) => today.add(Duration(days: i + 1)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text('Book Appointment', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.primary)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.onSurface), onPressed: () => Navigator.pop(context)),
        backgroundColor: AppColors.surface.withAlpha(230),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            _buildDoctorHeader(),
            const SizedBox(height: 28),
            _buildSectionTitle('Select Date'),
            const SizedBox(height: 12),
            _buildDateSelector(),
            const SizedBox(height: 24),
            _buildSectionTitle('Available Time'),
            const SizedBox(height: 12),
            _buildTimeSlots(),
            const SizedBox(height: 24),
            _buildSectionTitle('Reason for Visit'),
            const SizedBox(height: 12),
            _buildNotesField(),
            const SizedBox(height: 24),
            _buildSummary(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: PrimaryButton(
            onPressed: _selectedTime.isEmpty || _isLoading ? null : _confirmBooking,
            label: _isLoading ? 'Booking...' : 'Confirm Booking',
            icon: Icons.check_circle_outline,
            isLoading: _isLoading,
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(color: widget.doctor.avatarColor.withAlpha(26), borderRadius: BorderRadius.circular(18)),
            child: Center(
              child: Text(
                widget.doctor.name.split(' ').map((w) => w[0]).take(2).join(''),
                style: GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w800, color: widget.doctor.avatarColor),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.secondaryContainer, borderRadius: BorderRadius.circular(8)),
                      child: Text('Verified', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.onSecondaryContainer)),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.star, color: Color(0xFFFFB800), size: 13),
                    Text(' ${widget.doctor.rating}', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(widget.doctor.name, style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary)),
                Text('${widget.doctor.specialty} • ${widget.doctor.yearsExperience} yrs exp.', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.tertiary),
                    const SizedBox(width: 4),
                    Text(widget.doctor.location, style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant)),
                    const SizedBox(width: 12),
                    const Icon(Icons.payments_outlined, size: 14, color: AppColors.tertiary),
                    const SizedBox(width: 4),
                    Text('₵${widget.doctor.consultationFee.toStringAsFixed(0)}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.onSurface));
  }

  Widget _buildDateSelector() {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _calendarDates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final date = _calendarDates[i];
          final isSelected = _selectedDate.day == date.day && _selectedDate.month == date.month;
          final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          final dayName = dayNames[date.weekday - 1];
          final isAvail = widget.doctor.availableDays.any((d) => d.substring(0, 3).toLowerCase() == dayName.toLowerCase());

          return GestureDetector(
            onTap: isAvail ? () => setState(() { _selectedDate = date; _selectedTime = ''; }) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 56,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : (isAvail ? AppColors.surfaceContainerLowest : AppColors.surfaceContainerHigh),
                borderRadius: BorderRadius.circular(16),
                boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withAlpha(51), blurRadius: 12, offset: const Offset(0, 4))] : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(dayName, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: isSelected ? Colors.white : (isAvail ? AppColors.onSurfaceVariant : AppColors.outlineVariant))),
                  const SizedBox(height: 4),
                  Text('${date.day}', style: GoogleFonts.manrope(fontSize: 20, fontWeight: FontWeight.w800, color: isSelected ? Colors.white : (isAvail ? AppColors.onSurface : AppColors.outlineVariant))),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSlots() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 2.5, mainAxisSpacing: 10, crossAxisSpacing: 10),
      itemCount: widget.doctor.availableTimes.length,
      itemBuilder: (_, i) {
        final time = widget.doctor.availableTimes[i];
        final isSelected = _selectedTime == time;
        return GestureDetector(
          onTap: () => setState(() => _selectedTime = time),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withAlpha(51), blurRadius: 8, offset: const Offset(0, 3))] : null,
              border: isSelected ? null : Border.all(color: AppColors.outlineVariant.withAlpha(128)),
            ),
            child: Center(
              child: Text(time, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppColors.onSurface)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotesField() {
    return TextField(
      controller: _notesCtrl,
      maxLines: 3,
      style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
      decoration: InputDecoration(
        hintText: 'Briefly describe your symptoms or concern...',
        suffixText: 'Optional',
        suffixStyle: GoogleFonts.inter(fontSize: 10, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w700),
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildSummary() {
    if (_selectedTime.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(13), blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.tertiaryFixed, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.calendar_today, color: AppColors.tertiary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Selected Slot', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 0.8)),
                Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year} • $_selectedTime', style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
          ),
          Container(width: 1, height: 32, color: AppColors.outlineVariant.withAlpha(77)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Consultation', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 0.8)),
              Text('₵${widget.doctor.consultationFee.toStringAsFixed(0)}.00', style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.secondary)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmBooking() async {
    setState(() => _isLoading = true);
    try {
      final timeParts = _selectedTime.replaceAll(' AM', '').replaceAll(' PM', '').split(':');
      var hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      if (_selectedTime.contains('PM') && hour != 12) hour += 12;
      if (_selectedTime.contains('AM') && hour == 12) hour = 0;

      final dateTime = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, hour, minute);

      await context.read<AppProvider>().bookAppointment(
        doctor: widget.doctor,
        dateTime: dateTime,
        notes: _notesCtrl.text.isNotEmpty ? _notesCtrl.text : null,
      );

      // Send SMS confirmation
      final patient = context.read<AppProvider>().patient;
      if (patient != null) {
        await _sendSmsConfirmation(patient.phoneNumber, dateTime);
      }

      if (mounted) {
        _showSuccessDialog(dateTime);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendSmsConfirmation(String phone, DateTime apptTime) async {
    final msg = Uri.encodeComponent(
      'MediTrack: Your appointment with ${widget.doctor.name} at ${widget.doctor.hospital} is confirmed for ${apptTime.day}/${apptTime.month}/${apptTime.year} at $_selectedTime. Booking ID: GH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}-S',
    );
    final uri = Uri.parse('sms:$phone?body=$msg');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _showSuccessDialog(DateTime dateTime) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: AppColors.secondaryContainer, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, color: AppColors.secondary, size: 48),
              ),
              const SizedBox(height: 20),
              Text('Appointment Booked!', style: GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
              const SizedBox(height: 8),
              Text('Your appointment with ${widget.doctor.name} on ${dateTime.day}/${dateTime.month}/${dateTime.year} at $_selectedTime has been confirmed.', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant, height: 1.5)),
              const SizedBox(height: 24),
              PrimaryButton(
                onPressed: () { Navigator.pop(context); Navigator.pop(context); Navigator.pop(context); },
                label: 'Done',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
