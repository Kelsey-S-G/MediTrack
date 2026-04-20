import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/medication_model.dart';
import '../../services/app_provider.dart';
import '../../widgets/custom_button.dart';
import '../../services/notification_service.dart';

class AddMedicationScreen extends StatefulWidget {
  final Medication? existing;
  const AddMedicationScreen({super.key, this.existing});
  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _pillsCtrl = TextEditingController(text: '30');
  final _instructionsCtrl = TextEditingController();
  final _prescribedCtrl = TextEditingController();

  MedicationForm _form = MedicationForm.tablet;
  MedicationFrequency _frequency = MedicationFrequency.onceDaily;
  final List<TimeOfDay> _times = [const TimeOfDay(hour: 8, minute: 0)];
  bool _isLoading = false;

  static const _formLabels = {
    MedicationForm.tablet: 'Oral Tablet',
    MedicationForm.capsule: 'Capsule',
    MedicationForm.liquid: 'Liquid',
    MedicationForm.injection: 'Injection',
    MedicationForm.topical: 'Topical',
    MedicationForm.inhaler: 'Inhaler',
  };

  static const _freqLabels = {
    MedicationFrequency.onceDaily: 'Once daily',
    MedicationFrequency.twiceDaily: 'Twice daily',
    MedicationFrequency.thriceDaily: '3 times daily',
    MedicationFrequency.everyMorning: 'Every morning',
    MedicationFrequency.everyEvening: 'Every evening',
    MedicationFrequency.everyNight: 'Nightly',
    MedicationFrequency.asNeeded: 'As needed',
  };

  // Dynamic dosage label based on form type
  String get _dosageLabel {
    switch (_form) {
      case MedicationForm.tablet:
      case MedicationForm.capsule:
        return 'Dosage (e.g. 500mg)';
      case MedicationForm.liquid:
        return 'Dosage in ml (e.g. 10ml)';
      case MedicationForm.injection:
        return 'Dosage (e.g. 50mg/ml)';
      case MedicationForm.inhaler:
        return 'Puffs per dose (e.g. 2 puffs)';
      case MedicationForm.topical:
        return 'Application amount (e.g. thin layer)';
    }
  }

  // Dynamic quantity label based on form type
  String get _quantityLabel {
    switch (_form) {
      case MedicationForm.tablet:
      case MedicationForm.capsule:
        return 'Number of Pills';
      case MedicationForm.liquid:
        return 'Bottle Amount (ml)';
      case MedicationForm.injection:
        return 'Vials / Units';
      case MedicationForm.inhaler:
        return 'Total Puffs';
      case MedicationForm.topical:
        return 'Tube / Units';
    }
  }

  // Dynamic quantity hint based on form type
  String get _quantityHint {
    switch (_form) {
      case MedicationForm.tablet:
      case MedicationForm.capsule:
        return '30';
      case MedicationForm.liquid:
        return '200';
      case MedicationForm.injection:
        return '10';
      case MedicationForm.inhaler:
        return '200';
      case MedicationForm.topical:
        return '1';
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final m = widget.existing!;
      _nameCtrl.text = m.name;
      _dosageCtrl.text = m.dosage;
      _pillsCtrl.text = m.pillsTotal.toString();
      _instructionsCtrl.text = m.instructions ?? '';
      _prescribedCtrl.text = m.prescribedBy ?? '';
      _form = m.form;
      _frequency = m.frequency;
      _times.clear();
      _times.addAll(m.scheduleTimes.map((t) => TimeOfDay(hour: t.hour, minute: t.minute)));
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _pillsCtrl.dispose();
    _instructionsCtrl.dispose();
    _prescribedCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: index < _times.length ? _times[index] : const TimeOfDay(hour: 8, minute: 0),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        if (index < _times.length) _times[index] = picked;
        else _times.add(picked);
      });
    }
  }

  void _updateFrequency(MedicationFrequency freq) {
    setState(() {
      _frequency = freq;
      _times.clear();
      switch (freq) {
        case MedicationFrequency.twiceDaily:
          _times.addAll([const TimeOfDay(hour: 8, minute: 0), const TimeOfDay(hour: 20, minute: 0)]);
          break;
        case MedicationFrequency.thriceDaily:
          _times.addAll([const TimeOfDay(hour: 8, minute: 0), const TimeOfDay(hour: 14, minute: 0), const TimeOfDay(hour: 20, minute: 0)]);
          break;
        case MedicationFrequency.everyNight:
          _times.add(const TimeOfDay(hour: 21, minute: 0));
          break;
        case MedicationFrequency.everyEvening:
          _times.add(const TimeOfDay(hour: 18, minute: 0));
          break;
        default:
          _times.add(const TimeOfDay(hour: 8, minute: 0));
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      final pills = int.tryParse(_pillsCtrl.text) ?? 30;
      final med = Medication(
        id: widget.existing?.id ?? provider.generateMedicationId(),
        patientId: provider.patient?.id ?? '',
        name: _nameCtrl.text.trim(),
        dosage: _dosageCtrl.text.trim(),
        form: _form,
        frequency: _frequency,
        scheduleTimes: _times
            .map((t) => MedicationScheduleTime(hour: t.hour, minute: t.minute))
            .toList(),
        pillsRemaining: pills,
        pillsTotal: pills,
        instructions: _instructionsCtrl.text.trim().isNotEmpty ? _instructionsCtrl.text.trim() : null,
        prescribedBy: _prescribedCtrl.text.trim().isNotEmpty ? _prescribedCtrl.text.trim() : null,
        startDate: DateTime.now(),
        isActive: true,
        createdAt: widget.existing?.createdAt ?? DateTime.now(),
      );

      if (widget.existing != null) {
        await provider.updateMedication(med);
      } else {
        await provider.addMedication(med);
      }

      // Show a test notification immediately
      await NotificationService.instance.showMedicationReminder(med.name, med.dosage);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${med.name} ${widget.existing != null ? 'updated' : 'added'} ✓')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          widget.existing != null ? 'Edit Medication' : 'Add Medication',
          style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.primary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.surface.withAlpha(230),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Medication Form selector moved above Info so labels update immediately
              _sectionTitle('Medication Form'),
              const SizedBox(height: 10),
              _buildFormSelector(),
              const SizedBox(height: 20),
              _sectionTitle('Medication Info'),
              const SizedBox(height: 12),
              _field(_nameCtrl, 'Medication Name', Icons.medication, required: true),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field(_dosageCtrl, _dosageLabel, Icons.monitor_heart_outlined, required: true)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      _pillsCtrl,
                      _quantityLabel,
                      Icons.inventory_2_outlined,
                      inputType: TextInputType.number,
                      formatters: [FilteringTextInputFormatter.digitsOnly],
                      hint: _quantityHint,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _sectionTitle('Frequency'),
              const SizedBox(height: 10),
              _buildFrequencySelector(),
              const SizedBox(height: 20),
              _sectionTitle('Schedule Times'),
              const SizedBox(height: 10),
              ..._times.asMap().entries.map((e) => _buildTimeRow(e.key, e.value)),
              const SizedBox(height: 20),
              _field(_prescribedCtrl, 'Prescribed By (optional)', Icons.person_outline),
              const SizedBox(height: 12),
              _field(_instructionsCtrl, 'Special Instructions (optional)', Icons.notes_outlined, maxLines: 2),
              const SizedBox(height: 32),
              PrimaryButton(
                onPressed: _isLoading ? null : _save,
                label: widget.existing != null ? 'Update Medication' : 'Add Medication',
                icon: Icons.check,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
    text,
    style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.onSurface),
  );

  Widget _field(
      TextEditingController ctrl,
      String label,
      IconData icon, {
        TextInputType inputType = TextInputType.text,
        List<TextInputFormatter>? formatters,
        bool required = false,
        int maxLines = 1,
        String? hint,
      }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: inputType,
      inputFormatters: formatters,
      maxLines: maxLines,
      style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        labelStyle: GoogleFonts.inter(color: AppColors.onSurfaceVariant, fontSize: 13),
      ),
      validator: required ? (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null : null,
    );
  }

  Widget _buildFormSelector() {
    final forms = [
      MedicationForm.tablet,
      MedicationForm.capsule,
      MedicationForm.liquid,
      MedicationForm.injection,
      MedicationForm.inhaler,
      MedicationForm.topical,
    ];
    final formIcons = {
      MedicationForm.tablet: Icons.medication,
      MedicationForm.capsule: Icons.medication_liquid,
      MedicationForm.liquid: Icons.water_drop_outlined,
      MedicationForm.injection: Icons.vaccines_outlined,
      MedicationForm.inhaler: Icons.air,
      MedicationForm.topical: Icons.spa_outlined,
    };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: forms.map((f) {
        final sel = _form == f;
        return GestureDetector(
          onTap: () => setState(() {
            _form = f;
            // Reset quantity hint when form changes if still on default
            if (_pillsCtrl.text.isEmpty || _pillsCtrl.text == '30') {
              _pillsCtrl.text = _quantityHint;
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: sel ? AppColors.primary : AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(formIcons[f]!, color: sel ? Colors.white : AppColors.onSurfaceVariant, size: 16),
                const SizedBox(width: 6),
                Text(
                  _formLabels[f] ?? f.name,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: sel ? Colors.white : AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFrequencySelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: MedicationFrequency.values.map((f) {
        final sel = _frequency == f;
        return GestureDetector(
          onTap: () => _updateFrequency(f),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: sel ? AppColors.secondaryContainer : AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
              border: sel ? Border.all(color: AppColors.secondary.withAlpha(77)) : null,
            ),
            child: Text(
              _freqLabels[f] ?? f.name,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: sel ? AppColors.onSecondaryContainer : AppColors.onSurface,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTimeRow(int index, TimeOfDay time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _pickTime(index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.schedule, color: AppColors.primary, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      time.format(context),
                      style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onSurface),
                    ),
                    const Spacer(),
                    Text(
                      'Dose ${index + 1}',
                      style: GoogleFonts.inter(fontSize: 11, color: AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_times.length > 1) ...[
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => setState(() => _times.removeAt(index)),
              icon: const Icon(Icons.remove_circle_outline, color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }
}