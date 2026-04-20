import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/doctor_model.dart';
import '../../services/app_provider.dart';
import '../appointments/book_appointment_screen.dart';

class DoctorDetailScreen extends StatefulWidget {
  final Doctor doctor;
  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  bool _isFavourite = false;

  @override
  void initState() {
    super.initState();
    // Load favourite state from provider
    final provider = context.read<AppProvider>();
    _isFavourite = provider.isFavourite(widget.doctor.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text('Doctor Details', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.primary)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.onSurface), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            icon: Icon(
              _isFavourite ? Icons.favorite : Icons.favorite_border,
              color: _isFavourite ? AppColors.error : AppColors.onSurface,
            ),
            onPressed: () {
              final provider = context.read<AppProvider>();
              provider.toggleFavourite(widget.doctor.id);
              setState(() => _isFavourite = !_isFavourite);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(_isFavourite ? 'Added to favourites' : 'Removed from favourites'),
                duration: const Duration(seconds: 1),
              ));
            },
          ),
        ],
        backgroundColor: AppColors.surface.withAlpha(230),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildHero(context),
            const SizedBox(height: 20),
            _buildStats(),
            const SizedBox(height: 24),
            _buildSection('About', child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(20)),
              child: Text(widget.doctor.about, style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurfaceVariant, height: 1.6)),
            )),
            const SizedBox(height: 24),
            _buildSection('Specialties', child: Wrap(
              spacing: 8, runSpacing: 8,
              children: widget.doctor.specialties.map((s) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: AppColors.surfaceContainerHigh, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.medical_services, color: AppColors.primary, size: 14),
                    const SizedBox(width: 6),
                    Text(s, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
                  ],
                ),
              )).toList(),
            )),
            const SizedBox(height: 24),
            _buildSection('Education', child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
                border: const Border(left: BorderSide(color: AppColors.primary, width: 3)),
              ),
              child: Row(
                children: [
                  Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.primaryFixed, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.school, color: AppColors.primary, size: 20)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(widget.doctor.education, style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurface, height: 1.4))),
                ],
              ),
            )),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: widget.doctor.isAvailable
              ? DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(64), blurRadius: 20, offset: const Offset(0, 6))],
            ),
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookAppointmentScreen(doctor: widget.doctor))),
              icon: const Icon(Icons.calendar_today, color: Colors.white),
              label: Text('Book Appointment', style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          )
              : Container(
            height: 56,
            decoration: BoxDecoration(color: AppColors.surfaceContainerHigh, borderRadius: BorderRadius.circular(20)),
            child: Center(child: Text('Doctor Currently Unavailable', style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant))),
          ),
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(color: widget.doctor.avatarColor.withAlpha(26), borderRadius: BorderRadius.circular(24)),
          child: Center(
            child: Text(
              widget.doctor.name.split(' ').map((w) => w[0]).take(2).join(''),
              style: GoogleFonts.manrope(fontSize: 32, fontWeight: FontWeight.w800, color: widget.doctor.avatarColor),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.doctor.name, style: GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.3)),
              Text(widget.doctor.specialty, style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.doctor.isAvailable ? AppColors.secondaryContainer : AppColors.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.doctor.isAvailable ? 'Available' : 'Unavailable',
                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: widget.doctor.isAvailable ? AppColors.onSecondaryContainer : AppColors.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        _statCard(AppColors.tertiaryFixed, AppColors.onTertiaryFixedVariant, Icons.location_on, 'Location', widget.doctor.location),
        const SizedBox(width: 12),
        _statCard(AppColors.secondaryContainer, AppColors.onSecondaryContainer, Icons.payments_outlined, 'Consultation Fee', '₵${widget.doctor.consultationFee.toStringAsFixed(0)}.00'),
      ],
    );
  }

  Widget _statCard(Color bg, Color fg, IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: fg, size: 22),
            const SizedBox(height: 8),
            Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: fg.withAlpha(179), letterSpacing: 0.5)),
            const SizedBox(height: 2),
            Text(value, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: fg), maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, {required Widget child, String? actionLabel, VoidCallback? onAction}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary)),
            if (actionLabel != null) GestureDetector(onTap: onAction, child: Text(actionLabel, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary))),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}