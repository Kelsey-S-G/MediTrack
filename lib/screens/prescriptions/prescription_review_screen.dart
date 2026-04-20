import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/medication_model.dart';
import '../../services/app_provider.dart';
import '../../widgets/custom_button.dart';

class PrescriptionReviewScreen extends StatefulWidget {
  final File imageFile;
  const PrescriptionReviewScreen({super.key, required this.imageFile});
  @override
  State<PrescriptionReviewScreen> createState() => _PrescriptionReviewScreenState();
}

class _PrescriptionReviewScreenState extends State<PrescriptionReviewScreen> {
  final _nameCtrl = TextEditingController(text: 'Amoxicillin');
  final _dosageCtrl = TextEditingController(text: '500mg');
  final _freqCtrl = TextEditingController(text: 'Once Daily');
  final _durationCtrl = TextEditingController(text: '30 Days');
  final _notesCtrl = TextEditingController();
  bool _isLoading = false;
  bool _isAnalyzing = true;

  @override
  void initState() {
    super.initState();
    // Simulate AI scan
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isAnalyzing = false);
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _dosageCtrl.dispose(); _freqCtrl.dispose();
    _durationCtrl.dispose(); _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      final med = Medication(
        id: const Uuid().v4(),
        patientId: provider.patient?.id ?? '',
        name: _nameCtrl.text.trim(),
        dosage: _dosageCtrl.text.trim(),
        form: MedicationForm.capsule,
        frequency: MedicationFrequency.onceDaily,
        scheduleTimes: [MedicationScheduleTime(hour: 8, minute: 0)],
        pillsRemaining: 30,
        pillsTotal: 30,
        instructions: _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
        startDate: DateTime.now(),
        isActive: true,
        prescriptionImagePath: widget.imageFile.path,
        createdAt: DateTime.now(),
      );
      await provider.addMedication(med);
      if (mounted) _showSuccess();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccess() {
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
                decoration: const BoxDecoration(color: AppColors.secondaryContainer, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, color: AppColors.secondary, size: 48),
              ),
              const SizedBox(height: 20),
              Text('Success!', style: GoogleFonts.manrope(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(10)),
                child: Text('Our team verifies uploads within 15 minutes.', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 11, color: AppColors.onSurfaceVariant)),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                label: 'Go to Medications',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text('Prescription Upload', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.primary)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.onSurface), onPressed: () => Navigator.pop(context)),
        actions: [IconButton(icon: const Icon(Icons.help_outline, color: AppColors.onSurfaceVariant), onPressed: () {})],
        backgroundColor: AppColors.surface.withAlpha(230),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            if (!_isAnalyzing) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.secondaryContainer, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.secondary, size: 14),
                    const SizedBox(width: 6),
                    Text('Image Scanned Successfully', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.onSecondaryContainer)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text('Review Extraction', style: GoogleFonts.manrope(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
            const SizedBox(height: 6),
            Text('Please verify the details extracted from your prescription. You can edit any field if needed.', style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant, height: 1.5)),
            const SizedBox(height: 20),
            // Image Preview
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  Image.file(widget.imageFile, height: 200, width: double.infinity, fit: BoxFit.cover),
                  if (_isAnalyzing)
                    Container(
                      height: 200,
                      decoration: BoxDecoration(color: Colors.black.withAlpha(128), borderRadius: BorderRadius.circular(24)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: Colors.white),
                          const SizedBox(height: 12),
                          Text('Analyzing prescription...', style: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  if (!_isAnalyzing)
                    Positioned(
                      bottom: 12, right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withAlpha(230), borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          children: [
                            const Icon(Icons.zoom_in, color: AppColors.primary, size: 14),
                            const SizedBox(width: 4),
                            Text('View Full Image', style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (!_isAnalyzing) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Medication Details', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 0.8)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.primaryFixed, borderRadius: BorderRadius.circular(6)),
                    child: Text('AI Extracted', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 0.5)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(_nameCtrl, 'Medication Name', Icons.medication_outlined),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field(_dosageCtrl, 'Dosage', Icons.monitor_weight)),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_freqCtrl, 'Frequency', Icons.event_repeat)),
                ],
              ),
              const SizedBox(height: 12),
              _field(_durationCtrl, 'Duration', Icons.calendar_today_outlined),
              const SizedBox(height: 12),
              TextField(
                controller: _notesCtrl,
                maxLines: 3,
                style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
                decoration: InputDecoration(
                  labelText: 'Special Instructions (Optional)',
                  hintText: 'Add notes for your pharmacist...',
                  prefixIcon: const Icon(Icons.notes_outlined, color: AppColors.primary, size: 20),
                  labelStyle: GoogleFonts.inter(color: AppColors.onSurfaceVariant, fontSize: 13),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 28),
              PrimaryButton(onPressed: _isLoading ? null : _confirm, label: 'Confirm & Save', icon: Icons.task_alt, isLoading: _isLoading),
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.replay, color: AppColors.onSurfaceVariant, size: 16),
                  label: Text('Retake Photo', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon) {
    return TextFormField(
      controller: ctrl,
      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        labelStyle: GoogleFonts.inter(color: AppColors.onSurfaceVariant, fontSize: 13),
      ),
    );
  }
}
