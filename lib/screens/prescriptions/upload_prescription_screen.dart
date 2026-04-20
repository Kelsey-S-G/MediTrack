import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import 'prescription_review_screen.dart';

class UploadPrescriptionScreen extends StatefulWidget {
  const UploadPrescriptionScreen({super.key});
  @override
  State<UploadPrescriptionScreen> createState() => _UploadPrescriptionScreenState();
}

class _UploadPrescriptionScreenState extends State<UploadPrescriptionScreen> {
  final _picker = ImagePicker();
  bool _isCapturing = false;

  Future<void> _captureImage(ImageSource source) async {
    setState(() => _isCapturing = true);
    try {
      // Request permissions
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          if (mounted) _showPermissionError('Camera');
          return;
        }
      } else {
        // permission_handler v12: photos permission (iOS) / media access (Android)
        final status = await Permission.photos.request();
        if (!status.isGranted && !status.isLimited && !status.isProvisional) {
          if (mounted) _showPermissionError('Photo Library');
          return;
        }
      }

      final xFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (xFile != null && mounted) {
        final file = File(xFile.path);
        Navigator.push(context, MaterialPageRoute(builder: (_) => PrescriptionReviewScreen(imageFile: file)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  void _showPermissionError(String type) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('$type Permission Required', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
        content: Text('Please grant $type access in Settings to upload prescriptions.', style: GoogleFonts.inter(color: AppColors.onSurfaceVariant)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.manrope(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w700))),
          ElevatedButton(
            onPressed: () { openAppSettings(); Navigator.pop(context); },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('Open Settings', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ],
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
        actions: [IconButton(icon: const Icon(Icons.help_outline, color: AppColors.onSurfaceVariant), onPressed: _showHelp)],
        backgroundColor: AppColors.surface.withAlpha(230),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('Submit Your Prescription', style: GoogleFonts.manrope(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.onSurface, letterSpacing: -0.5)),
            const SizedBox(height: 6),
            Text('Take a clear photo of your physical prescription to start your order.', style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurfaceVariant, height: 1.5)),
            const SizedBox(height: 32),
            // Camera CTA
            GestureDetector(
              onTap: _isCapturing ? null : () => _captureImage(ImageSource.camera),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 100, height: 100,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
                          shape: BoxShape.circle,
                        ),
                        child: _isCapturing
                            ? const Padding(padding: EdgeInsets.all(28), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                            : const Icon(Icons.photo_camera, color: Colors.white, size: 48),
                      ),
                      const SizedBox(height: 20),
                      Text('Capture Prescription', style: GoogleFonts.manrope(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
                      const SizedBox(height: 4),
                      Text('Use your camera for instant upload', style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant)),
                      const SizedBox(height: 20),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(51), blurRadius: 16, offset: const Offset(0, 6))],
                        ),
                        child: ElevatedButton(
                          onPressed: _isCapturing ? null : () => _captureImage(ImageSource.camera),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                            minimumSize: const Size(double.infinity, 52),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: Text('Launch Camera', style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Gallery option
            GestureDetector(
              onTap: _isCapturing ? null : () => _captureImage(ImageSource.gallery),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.outlineVariant.withAlpha(128)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.image_outlined, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Upload from Gallery', style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                          Text('Select an existing photo or PDF', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.outlineVariant),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text('Best Results Guide', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 0.8)),
            const SizedBox(height: 12),
            _buildTipsGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsGrid() {
    final tips = [
      (Icons.light_mode_outlined, AppColors.tertiaryFixed, AppColors.tertiary, 'Good Lighting', 'Avoid shadows and heavy glares on glossy paper.'),
      (Icons.zoom_in, AppColors.secondaryContainer, AppColors.onSecondaryContainer, 'Stay Focused', 'Keep all text clearly visible and centered.'),
    ];
    return Column(
      children: [
        Row(
          children: tips.map((t) => Expanded(
            child: Container(
              margin: EdgeInsets.only(right: tips.indexOf(t) == 0 ? 8 : 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: t.$2, borderRadius: BorderRadius.circular(10)),
                    child: Icon(t.$1, color: t.$3, size: 18),
                  ),
                  const SizedBox(height: 10),
                  Text(t.$4, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                  const SizedBox(height: 4),
                  Text(t.$5, style: GoogleFonts.inter(fontSize: 11, color: AppColors.onSurfaceVariant, height: 1.4)),
                ],
              ),
            ),
          )).toList(),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              const Icon(Icons.shield_outlined, color: AppColors.secondary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Privacy First', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                    const SizedBox(height: 2),
                    Text('Your data is encrypted and handled only by certified pharmacists.', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showHelp() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How to Upload', style: GoogleFonts.manrope(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
            const SizedBox(height: 16),
            ...['Place prescription on a flat, well-lit surface', 'Hold phone steady and frame all text', 'Our system will auto-detect medication details', 'Review and confirm before saving'].asMap().entries.map((e) =>
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 28, height: 28,
                      decoration: const BoxDecoration(color: AppColors.primaryFixed, shape: BoxShape.circle),
                      child: Center(child: Text('${e.key + 1}', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 12))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(e.value, style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurfaceVariant))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
