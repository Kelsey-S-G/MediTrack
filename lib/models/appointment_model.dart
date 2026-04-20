import "package:flutter/material.dart";

enum AppointmentStatus { upcoming, completed, cancelled, missed }

class Appointment {
  final String id;
  final String patientId;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String doctorHospital;
  final String doctorImageUrl;
  final DateTime dateTime;
  final AppointmentStatus status;
  final String? notes;
  final String bookingId;

  Appointment({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.doctorHospital,
    required this.doctorImageUrl,
    required this.dateTime,
    required this.status,
    this.notes,
    required this.bookingId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'doctorSpecialty': doctorSpecialty,
        'doctorHospital': doctorHospital,
        'doctorImageUrl': doctorImageUrl,
        'dateTime': dateTime.toIso8601String(),
        'status': status.name,
        'notes': notes,
        'bookingId': bookingId,
      };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'],
        patientId: json['patientId'],
        doctorId: json['doctorId'],
        doctorName: json['doctorName'],
        doctorSpecialty: json['doctorSpecialty'],
        doctorHospital: json['doctorHospital'],
        doctorImageUrl: json['doctorImageUrl'],
        dateTime: DateTime.parse(json['dateTime']),
        status: AppointmentStatus.values.firstWhere((e) => e.name == json['status']),
        notes: json['notes'],
        bookingId: json['bookingId'],
      );

  Appointment copyWith({
    AppointmentStatus? status,
    String? notes,
    DateTime? dateTime,
  }) => Appointment(
        id: id,
        patientId: patientId,
        doctorId: doctorId,
        doctorName: doctorName,
        doctorSpecialty: doctorSpecialty,
        doctorHospital: doctorHospital,
        doctorImageUrl: doctorImageUrl,
        dateTime: dateTime ?? this.dateTime,
        status: status ?? this.status,
        notes: notes ?? this.notes,
        bookingId: bookingId,
      );

  Color get statusColor {
    switch (status) {
      case AppointmentStatus.upcoming:
        return const Color(0xFF93F9A2);
      case AppointmentStatus.completed:
        return const Color(0xFF005EB8);
      case AppointmentStatus.cancelled:
        return const Color(0xFFFFDAD6);
      case AppointmentStatus.missed:
        return const Color(0xFFFFDAD6);
    }
  }

  Color get statusTextColor {
    switch (status) {
      case AppointmentStatus.upcoming:
        return const Color(0xFF007430);
      case AppointmentStatus.completed:
        return const Color(0xFFC8DAFF);
      case AppointmentStatus.cancelled:
        return const Color(0xFF93000A);
      case AppointmentStatus.missed:
        return const Color(0xFF93000A);
    }
  }

  String get statusLabel {
    switch (status) {
      case AppointmentStatus.upcoming:
        return 'Upcoming';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.missed:
        return 'Missed';
    }
  }
}
