import 'package:flutter/material.dart';

enum MedicationFrequency { onceDaily, twiceDaily, thriceDaily, everyMorning, everyEvening, everyNight, asNeeded }
enum MedicationForm { tablet, capsule, liquid, injection, topical, inhaler }
enum MedicationStatus { taken, pending, skipped, low }

class MedicationScheduleTime {
  final int hour;
  final int minute;
  bool taken;

  MedicationScheduleTime({
    required this.hour,
    required this.minute,
    this.taken = false,
  });

  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);

  String get formattedTime {
    final period = hour < 12 ? 'AM' : 'PM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute $period';
  }

  Map<String, dynamic> toJson() => {'hour': hour, 'minute': minute, 'taken': taken};
  factory MedicationScheduleTime.fromJson(Map<String, dynamic> json) => MedicationScheduleTime(
        hour: json['hour'],
        minute: json['minute'],
        taken: json['taken'] ?? false,
      );
}

class Medication {
  final String id;
  final String patientId;
  final String name;
  final String dosage;
  final MedicationForm form;
  final MedicationFrequency frequency;
  final List<MedicationScheduleTime> scheduleTimes;
  final int pillsRemaining;
  final int pillsTotal;
  final String? instructions;
  final String? prescribedBy;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final String? prescriptionImagePath;
  final DateTime createdAt;

  Medication({
    required this.id,
    required this.patientId,
    required this.name,
    required this.dosage,
    required this.form,
    required this.frequency,
    required this.scheduleTimes,
    required this.pillsRemaining,
    required this.pillsTotal,
    this.instructions,
    this.prescribedBy,
    required this.startDate,
    this.endDate,
    required this.isActive,
    this.prescriptionImagePath,
    required this.createdAt,
  });

  bool get isLowStock => pillsRemaining <= 5;
  double get stockPercentage => pillsTotal > 0 ? pillsRemaining / pillsTotal : 0;

  String get frequencyLabel {
    switch (frequency) {
      case MedicationFrequency.onceDaily: return 'Once daily';
      case MedicationFrequency.twiceDaily: return 'Twice daily';
      case MedicationFrequency.thriceDaily: return '3 times daily';
      case MedicationFrequency.everyMorning: return 'Every morning';
      case MedicationFrequency.everyEvening: return 'Every evening';
      case MedicationFrequency.everyNight: return 'Nightly';
      case MedicationFrequency.asNeeded: return 'As needed';
    }
  }

  String get formLabel {
    switch (form) {
      case MedicationForm.tablet: return 'Oral Tablet';
      case MedicationForm.capsule: return 'Capsule';
      case MedicationForm.liquid: return 'Liquid';
      case MedicationForm.injection: return 'Injection';
      case MedicationForm.topical: return 'Topical';
      case MedicationForm.inhaler: return 'Inhaler';
    }
  }

  String get nextDoseTime {
    final now = TimeOfDay.now();
    for (final time in scheduleTimes) {
      if (!time.taken) {
        if (time.hour > now.hour || (time.hour == now.hour && time.minute > now.minute)) {
          return time.formattedTime;
        }
      }
    }
    if (scheduleTimes.isNotEmpty) {
      return 'Tomorrow ${scheduleTimes.first.formattedTime}';
    }
    return 'N/A';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'name': name,
        'dosage': dosage,
        'form': form.name,
        'frequency': frequency.name,
        'scheduleTimes': scheduleTimes.map((t) => t.toJson()).toList(),
        'pillsRemaining': pillsRemaining,
        'pillsTotal': pillsTotal,
        'instructions': instructions,
        'prescribedBy': prescribedBy,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'isActive': isActive,
        'prescriptionImagePath': prescriptionImagePath,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Medication.fromJson(Map<String, dynamic> json) => Medication(
        id: json['id'],
        patientId: json['patientId'],
        name: json['name'],
        dosage: json['dosage'],
        form: MedicationForm.values.firstWhere((e) => e.name == json['form'], orElse: () => MedicationForm.tablet),
        frequency: MedicationFrequency.values.firstWhere((e) => e.name == json['frequency'], orElse: () => MedicationFrequency.onceDaily),
        scheduleTimes: (json['scheduleTimes'] as List).map((t) => MedicationScheduleTime.fromJson(t as Map<String, dynamic>)).toList(),
        pillsRemaining: json['pillsRemaining'],
        pillsTotal: json['pillsTotal'],
        instructions: json['instructions'],
        prescribedBy: json['prescribedBy'],
        startDate: DateTime.parse(json['startDate']),
        endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
        isActive: json['isActive'],
        prescriptionImagePath: json['prescriptionImagePath'],
        createdAt: DateTime.parse(json['createdAt']),
      );

  Medication copyWith({
    String? name,
    String? dosage,
    int? pillsRemaining,
    bool? isActive,
    List<MedicationScheduleTime>? scheduleTimes,
    String? instructions,
  }) => Medication(
        id: id,
        patientId: patientId,
        name: name ?? this.name,
        dosage: dosage ?? this.dosage,
        form: form,
        frequency: frequency,
        scheduleTimes: scheduleTimes ?? this.scheduleTimes,
        pillsRemaining: pillsRemaining ?? this.pillsRemaining,
        pillsTotal: pillsTotal,
        instructions: instructions ?? this.instructions,
        prescribedBy: prescribedBy,
        startDate: startDate,
        endDate: endDate,
        isActive: isActive ?? this.isActive,
        prescriptionImagePath: prescriptionImagePath,
        createdAt: createdAt,
      );
}
