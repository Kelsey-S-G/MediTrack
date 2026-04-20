import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/medication_model.dart';
import '../models/appointment_model.dart';
import '../models/patient_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();

  late Box _patientBox;
  late Box _appointmentBox;
  late Box _medicationBox;
  late Box _settingsBox;

  Future<void> init() async {
    _patientBox = await Hive.openBox('patients');
    _appointmentBox = await Hive.openBox('appointments');
    _medicationBox = await Hive.openBox('medications');
    _settingsBox = await Hive.openBox('settings');
  }

  Future<void> savePatient(Patient p) async =>
      _patientBox.put('current', jsonEncode(p.toJson()));

  Patient? getPatient() {
    final d = _patientBox.get('current');
    if (d == null) return null;
    return Patient.fromJson(jsonDecode(d as String) as Map<String, dynamic>);
  }

  bool get hasPatient => _patientBox.containsKey('current');

  /// Removes the current patient record (used on logout).
  Future<void> clearPatient() async {
    await _patientBox.delete('current');
    await _appointmentBox.clear();
    await _medicationBox.clear();
  }

  Future<void> saveAppointment(Appointment a) async =>
      _appointmentBox.put(a.id, jsonEncode(a.toJson()));

  List<Appointment> getAppointments() {
    return _appointmentBox.values
        .map((v) => Appointment.fromJson(jsonDecode(v as String) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  Appointment? getAppointment(String id) {
    final d = _appointmentBox.get(id);
    if (d == null) return null;
    return Appointment.fromJson(jsonDecode(d as String) as Map<String, dynamic>);
  }

  Future<void> deleteAppointment(String id) => _appointmentBox.delete(id);

  Future<void> saveMedication(Medication m) async =>
      _medicationBox.put(m.id, jsonEncode(m.toJson()));

  List<Medication> getMedications() {
    return _medicationBox.values
        .map((v) => Medication.fromJson(jsonDecode(v as String) as Map<String, dynamic>))
        .toList();
  }

  Medication? getMedication(String id) {
    final d = _medicationBox.get(id);
    if (d == null) return null;
    return Medication.fromJson(jsonDecode(d as String) as Map<String, dynamic>);
  }

  Future<void> deleteMedication(String id) => _medicationBox.delete(id);

  Future<void> setSetting(String key, dynamic value) => _settingsBox.put(key, value);
  dynamic getSetting(String key, {dynamic defaultValue}) =>
      _settingsBox.get(key, defaultValue: defaultValue);

  Future<void> seedSampleData(String patientId) async {
    if (_medicationBox.isNotEmpty) return;
    final now = DateTime.now();

    final meds = [
      Medication(
        id: 'med_001', patientId: patientId, name: 'Metformin', dosage: '500mg',
        form: MedicationForm.tablet, frequency: MedicationFrequency.twiceDaily,
        scheduleTimes: [MedicationScheduleTime(hour: 8, minute: 0, taken: true), MedicationScheduleTime(hour: 20, minute: 0)],
        pillsRemaining: 42, pillsTotal: 60,
        instructions: 'Take with meals', prescribedBy: 'Dr. Kwesi Mensah',
        startDate: now.subtract(const Duration(days: 18)),
        endDate: now.add(const Duration(days: 42)), isActive: true, createdAt: now,
      ),
      Medication(
        id: 'med_002', patientId: patientId, name: 'Lisinopril', dosage: '10mg',
        form: MedicationForm.tablet, frequency: MedicationFrequency.onceDaily,
        scheduleTimes: [MedicationScheduleTime(hour: 8, minute: 0)],
        pillsRemaining: 4, pillsTotal: 30,
        instructions: 'Take in the morning', prescribedBy: 'Dr. Kwesi Mensah',
        startDate: now.subtract(const Duration(days: 26)),
        isActive: true, createdAt: now,
      ),
      Medication(
        id: 'med_003', patientId: patientId, name: 'Atorvastatin', dosage: '20mg',
        form: MedicationForm.tablet, frequency: MedicationFrequency.everyNight,
        scheduleTimes: [MedicationScheduleTime(hour: 21, minute: 0)],
        pillsRemaining: 28, pillsTotal: 30,
        instructions: 'Take at bedtime', prescribedBy: 'Dr. Kwesi Mensah',
        startDate: now.subtract(const Duration(days: 2)),
        isActive: true, createdAt: now,
      ),
    ];
    for (final m in meds) await saveMedication(m);

    final appt = Appointment(
      id: 'apt_001', patientId: patientId,
      doctorId: 'doc_001', doctorName: 'Dr. Kwesi Mensah',
      doctorSpecialty: 'Senior Cardiologist', doctorHospital: 'Ridge Medical Centre',
      doctorImageUrl: 'https://ui-avatars.com/api/?name=KM&background=005eb8&color=fff&size=200',
      dateTime: now.add(const Duration(days: 3, hours: 10, minutes: 30)),
      status: AppointmentStatus.upcoming,
      notes: 'Follow-up on hypertension management',
      bookingId: 'GH-88291-S',
    );
    await saveAppointment(appt);
  }
}