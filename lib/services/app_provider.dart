// lib/services/app_provider.dart
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/appointment_model.dart';
import '../models/doctor_model.dart';
import '../models/medication_model.dart';
import '../models/patient_model.dart';
import 'database_service.dart';
import 'notification_service.dart';
import 'supabase_service.dart';

class AppProvider extends ChangeNotifier {
  final _db       = DatabaseService.instance;
  final _notif    = NotificationService.instance;
  final _supabase = SupabaseService.instance;
  final _uuid     = const Uuid();

  Patient? _patient;
  List<Appointment> _appointments = [];
  List<Medication>  _medications  = [];
  Set<String>       _favouriteDoctorIds = {};
  bool              _isLoading = false;

  Patient? get patient => _patient;
  List<Appointment> get appointments => _appointments;
  List<Medication>  get medications  => _medications;
  bool get isLoading => _isLoading;

  /// True if there's an authenticated Supabase session OR a cached profile in Hive.
  bool get hasPatient => _patient != null || _supabase.isSignedIn;

  List<Appointment> get upcomingAppointments => _appointments
      .where((a) =>
          a.status == AppointmentStatus.upcoming &&
          a.dateTime.isAfter(DateTime.now()))
      .toList();

  List<Medication> get activeMedications =>
      _medications.where((m) => m.isActive).toList();

  List<Medication> get lowStockMedications =>
      activeMedications.where((m) => m.isLowStock).toList();

  // --------------------------- Favourites ---------------------------------
  bool isFavourite(String doctorId) => _favouriteDoctorIds.contains(doctorId);

  void toggleFavourite(String doctorId) {
    if (_favouriteDoctorIds.contains(doctorId)) {
      _favouriteDoctorIds.remove(doctorId);
    } else {
      _favouriteDoctorIds.add(doctorId);
    }
    _db.setSetting('favourites', _favouriteDoctorIds.toList());
    notifyListeners();
  }

  List<Doctor> get favouriteDoctors => Doctor.sampleDoctors
      .where((d) => _favouriteDoctorIds.contains(d.id))
      .toList();

  // --------------------------- Bootstrapping ------------------------------

  /// Call on app launch. If a Supabase session is active (persisted from last
  /// run), fetch the fresh profile from the server; otherwise fall back to the
  /// Hive cache.
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    if (_supabase.isSignedIn) {
      try {
        final fresh = await _supabase.restoreSession();
        if (fresh != null) {
          _patient = fresh;
          await _db.savePatient(fresh);
        }
      } catch (_) {
        // Network hiccup — fall through to Hive cache.
      }
    }
    _patient      ??= _db.getPatient();
    _appointments  = _db.getAppointments();
    _medications   = _db.getMedications();
    final favList  = _db.getSetting('favourites', defaultValue: <dynamic>[])
        as List<dynamic>;
    _favouriteDoctorIds = favList.map((e) => e.toString()).toSet();

    _isLoading = false;
    notifyListeners();
  }

  // ---------------------------- Auth --------------------------------------
  Future<void> registerPatient({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phoneNumber,
    required String dateOfBirth,
    required String gender,
    required String bloodGroup,
    required String emergencyContact,
  }) async {
    final patient = await _supabase.registerPatient(
      firstName:        firstName,
      lastName:         lastName,
      email:            email,
      password:         password,
      phoneNumber:      phoneNumber,
      dateOfBirth:      dateOfBirth,
      gender:           gender,
      bloodGroup:       bloodGroup,
      emergencyContact: emergencyContact,
    );

    await _db.savePatient(patient);
    _patient = patient;
    await _db.seedSampleData(patient.id);
    await loadData();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final patient = await _supabase.signIn(email: email, password: password);
    await _db.savePatient(patient);
    _patient = patient;
    await loadData();
  }

  Future<void> updatePatient(Patient patient) async {
    await _supabase.updatePatient(patient);
    await _db.savePatient(patient);
    _patient = patient;
    notifyListeners();
  }

  Future<void> logout() async {
    await _supabase.signOut();
    await _db.clearPatient();
    _patient            = null;
    _appointments       = [];
    _medications        = [];
    _favouriteDoctorIds = {};
    notifyListeners();
  }

  // ------------------------ Appointments ----------------------------------
  Future<void> bookAppointment({
    required Doctor doctor,
    required DateTime dateTime,
    String? notes,
  }) async {
    final apptId = _uuid.v4();
    final appointment = Appointment(
      id: apptId,
      patientId: _patient?.id ?? '',
      doctorId: doctor.id,
      doctorName: doctor.name,
      doctorSpecialty: doctor.specialty,
      doctorHospital: doctor.hospital,
      doctorImageUrl: doctor.imageUrl,
      dateTime: dateTime,
      status: AppointmentStatus.upcoming,
      notes: notes,
      bookingId:
          'GH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}-S',
    );
    await _db.saveAppointment(appointment);
    await _notif.scheduleAppointmentAlert(appointment);
    _appointments = _db.getAppointments();
    notifyListeners();
  }

  Future<void> cancelAppointment(String id) async {
    final appt = _db.getAppointment(id);
    if (appt == null) return;
    final updated = appt.copyWith(status: AppointmentStatus.cancelled);
    await _db.saveAppointment(updated);
    await _notif.cancelAppointmentAlert(id);
    _appointments = _db.getAppointments();
    notifyListeners();
  }

  Future<void> rescheduleAppointment(String id, DateTime newDateTime) async {
    final appt = _db.getAppointment(id);
    if (appt == null) return;
    final updated = appt.copyWith(dateTime: newDateTime);
    await _db.saveAppointment(updated);
    await _notif.cancelAppointmentAlert(id);
    await _notif.scheduleAppointmentAlert(updated);
    _appointments = _db.getAppointments();
    notifyListeners();
  }

  // ------------------------ Medications -----------------------------------
  Future<void> addMedication(Medication medication) async {
    await _db.saveMedication(medication);
    await _notif.scheduleMedicationReminders(medication);
    _medications = _db.getMedications();
    notifyListeners();
  }

  Future<void> updateMedication(Medication medication) async {
    await _db.saveMedication(medication);
    await _notif.scheduleMedicationReminders(medication);
    _medications = _db.getMedications();
    notifyListeners();
  }

  Future<void> markMedicationTaken(
      String medicationId, int scheduleIndex) async {
    final med = _db.getMedication(medicationId);
    if (med == null) return;
    final updatedTimes = List<MedicationScheduleTime>.from(med.scheduleTimes);
    if (scheduleIndex < updatedTimes.length) {
      updatedTimes[scheduleIndex] = MedicationScheduleTime(
        hour:   updatedTimes[scheduleIndex].hour,
        minute: updatedTimes[scheduleIndex].minute,
        taken:  true,
      );
    }
    final updated = med.copyWith(scheduleTimes: updatedTimes);
    await _db.saveMedication(updated);
    _medications = _db.getMedications();
    notifyListeners();
  }

  Future<void> deleteMedication(String id) async {
    await _db.deleteMedication(id);
    await _notif.cancelMedicationReminders(id);
    _medications = _db.getMedications();
    notifyListeners();
  }

  String generateMedicationId() => _uuid.v4();

  // ------------------------ Derived values --------------------------------
  double get healthScore {
    final total = activeMedications.expand((m) => m.scheduleTimes).length;
    if (total == 0) return 85;
    final taken = activeMedications
        .expand((m) => m.scheduleTimes)
        .where((t) => t.taken)
        .length;
    return 60 + (taken / total * 40);
  }
}
