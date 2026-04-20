import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/doctor_model.dart';
import 'doctor_detail_screen.dart';

class DoctorSearchScreen extends StatefulWidget {
  const DoctorSearchScreen({super.key});
  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedSpecialty = 'All';

  // Specialties match the specialty field in the Doctor model
  final List<String> _specialties = ['All', 'Cardiologist', 'Pediatric', 'General', 'Dermatologist'];

  List<Doctor> get _filtered {
    var docs = Doctor.sampleDoctors;
    if (_query.isNotEmpty) {
      docs = docs.where((d) => d.name.toLowerCase().contains(_query.toLowerCase()) || d.specialty.toLowerCase().contains(_query.toLowerCase())).toList();
    }
    if (_selectedSpecialty != 'All') {
      docs = docs.where((d) => d.specialty.toLowerCase().contains(_selectedSpecialty.toLowerCase())).toList();
    }
    return docs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: Text('Find a Specialist', style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 22)),
              centerTitle: false,
              floating: true,
              backgroundColor: AppColors.surface.withAlpha(230),
              leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.onSurface), onPressed: () => Navigator.pop(context)),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(delegate: SliverChildListDelegate([
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search doctor or clinic...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.outline),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(icon: const Icon(Icons.clear, color: AppColors.outline, size: 18), onPressed: () { _searchCtrl.clear(); setState(() => _query = ''); })
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _specialties.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final sel = _selectedSpecialty == _specialties[i];
                      return GestureDetector(
                        onTap: () => setState(() => _selectedSpecialty = _specialties[i]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: sel ? AppColors.primary : AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(_specialties[i], style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: sel ? Colors.white : AppColors.onSurfaceVariant)),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Text('${_filtered.length} doctors found', style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                ..._filtered.map((doc) => _buildDoctorCard(context, doc)),
                const SizedBox(height: 100),
              ])),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(BuildContext context, Doctor doc) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doc))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(13), blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(color: doc.avatarColor.withAlpha(26), borderRadius: BorderRadius.circular(18)),
                  child: Center(
                    child: Text(
                      doc.name.split(' ').map((w) => w[0]).take(2).join(''),
                      style: GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w800, color: doc.avatarColor),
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
                            decoration: BoxDecoration(
                              color: doc.isAvailable ? AppColors.secondaryContainer : AppColors.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              doc.isAvailable ? 'Available' : 'Unavailable',
                              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: doc.isAvailable ? AppColors.onSecondaryContainer : AppColors.onErrorContainer),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(doc.name, style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
                      Text(doc.specialty, style: GoogleFonts.inter(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: AppColors.onSurfaceVariant, size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(doc.hospital, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.onSurfaceVariant))),
                  // Only show Book button if available
                  if (doc.isAvailable)
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doc))),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Book', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.surfaceContainerHigh, borderRadius: BorderRadius.circular(20)),
                      child: Text('Unavailable', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}