import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/medication_model.dart';
import '../../services/app_provider.dart';
import '../../widgets/section_header.dart';
import 'add_medication_screen.dart';
import '../prescriptions/upload_prescription_screen.dart';
import 'medication_detail_screen.dart';

class MedicationListScreen extends StatelessWidget {
  const MedicationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final meds = provider.activeMedications;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text('Medications', style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 22)),
        centerTitle: false,
        backgroundColor: AppColors.surface.withAlpha(230),
        automaticallyImplyLeading: false,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (provider.patient != null) ...[
                  Text('Hello, ${provider.patient!.firstName}', style: GoogleFonts.manrope(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
                  Text('You have ${meds.length} medication${meds.length == 1 ? '' : 's'} scheduled today.', style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                ],
                _buildQuickActions(context),
                const SizedBox(height: 28),
                SectionHeader(title: 'Current Medications', actionLabel: null, onAction: null),
                const SizedBox(height: 4),
                if (provider.lowStockMedications.isNotEmpty) _buildLowStockBanner(context, provider.lowStockMedications.length),
                const SizedBox(height: 12),
                if (meds.isEmpty) _buildEmpty(context),
                ...meds.map((m) => _buildMedCard(context, m, provider)),
                const SizedBox(height: 24),
                _buildCompletedSection(context, provider),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMedicationScreen())),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(51), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.add_circle_outline, color: Colors.white, size: 28),
                  const SizedBox(height: 10),
                  Text('Add New', style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadPrescriptionScreen())),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.upload_file, color: AppColors.onSecondaryContainer, size: 28),
                  const SizedBox(height: 10),
                  Text('Upload Rx', style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.onSecondaryContainer)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLowStockBanner(BuildContext context, int count) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withAlpha(51)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text('$count medication${count > 1 ? 's are' : ' is'} running low. Consider refilling soon.', style: GoogleFonts.inter(fontSize: 13, color: AppColors.onErrorContainer, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildMedCard(BuildContext context, Medication med, AppProvider provider) {
    final isLow = med.isLowStock;
    final allTaken = med.scheduleTimes.every((t) => t.taken);

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MedicationDetailScreen(medication: med))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          border: Border(left: BorderSide(color: isLow ? AppColors.error : AppColors.secondary, width: 3)),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(med.name, style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
                      const SizedBox(height: 2),
                      Text('${med.dosage} • ${med.formLabel}', style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: allTaken ? AppColors.secondaryContainer : (isLow ? AppColors.errorContainer : AppColors.tertiaryFixed),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(allTaken ? Icons.check_circle : Icons.schedule, size: 12, color: allTaken ? AppColors.secondary : (isLow ? AppColors.error : AppColors.tertiary)),
                      const SizedBox(width: 4),
                      Text(
                        allTaken ? 'Taken' : (isLow ? 'Low Stock' : 'Next: ${med.nextDoseTime}'),
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: allTaken ? AppColors.onSecondaryContainer : (isLow ? AppColors.onErrorContainer : AppColors.onTertiaryFixed)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  Expanded(child: _statItem('Frequency', med.frequencyLabel)),
                  Container(width: 1, height: 28, color: AppColors.outlineVariant.withAlpha(128)),
                  Expanded(
                    child: _statItem('Remaining', '${med.pillsRemaining} Pills',
                      valueColor: isLow ? AppColors.error : null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MedicationDetailScreen(medication: med))),
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary, minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 4)),
                  child: Text('Details', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700)),
                ),
                Row(
                  children: [
                    if (isLow) ...[
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondaryContainer,
                          foregroundColor: AppColors.onSecondaryContainer,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        child: Text('Refill Now', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                    ],
                    GestureDetector(
                      onTap: () {
                        final nextIdx = med.scheduleTimes.indexWhere((t) => !t.taken);
                        if (nextIdx >= 0) {
                          provider.markMedicationTaken(med.id, nextIdx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${med.name} marked as taken ✓'), duration: const Duration(seconds: 2)),
                          );
                        }
                      },
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: allTaken ? AppColors.secondaryContainer : AppColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(allTaken ? Icons.check_circle : Icons.check_circle_outline, color: allTaken ? AppColors.secondary : AppColors.onSurfaceVariant, size: 22),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text(value, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: valueColor ?? AppColors.onSurface)),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(Icons.medication_outlined, size: 56, color: AppColors.outlineVariant),
          const SizedBox(height: 12),
          Text('No medications added yet', style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text('Add your first medication to start tracking', style: GoogleFonts.inter(fontSize: 13, color: AppColors.outline)),
        ],
      ),
    );
  }

  Widget _buildCompletedSection(BuildContext context, AppProvider provider) {
    final completed = provider.medications.where((m) => !m.isActive).toList();
    if (completed.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Completed Courses', style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.onSurfaceVariant.withAlpha(153))),
        const SizedBox(height: 12),
        ...completed.map((m) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: AppColors.surfaceContainerHigh, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.medication, color: AppColors.onSurfaceVariant, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.name, style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant)),
                    Text('Completed', style: GoogleFonts.inter(fontSize: 12, color: AppColors.outline)),
                  ],
                ),
              ),
              const Icon(Icons.verified, color: AppColors.secondary, size: 20),
            ],
          ),
        )),
      ],
    );
  }
}
