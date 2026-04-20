import 'package:flutter/material.dart';

class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String hospital;
  final String location;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final int yearsExperience;
  final double consultationFee;
  final bool isAvailable;
  final String about;
  final List<String> specialties;
  final String education;
  final List<String> availableDays;
  final List<String> availableTimes;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.yearsExperience,
    required this.consultationFee,
    required this.isAvailable,
    required this.about,
    required this.specialties,
    required this.education,
    required this.availableDays,
    required this.availableTimes,
  });

  static final List<Doctor> sampleDoctors = [
    const Doctor(
      id: 'doc_001',
      name: 'Dr. Kwesi Mensah',
      specialty: 'Senior Cardiologist',
      hospital: 'Ridge Medical Centre',
      location: 'Ridge, Accra',
      imageUrl: 'https://ui-avatars.com/api/?name=Kwesi+Mensah&background=005eb8&color=fff&size=200',
      rating: 4.9,
      reviewCount: 120,
      yearsExperience: 12,
      consultationFee: 250.00,
      isAvailable: true,
      about: 'Dr. Kwesi Mensah is a distinguished Senior Cardiologist with over 12 years of experience in managing complex heart conditions. He is known for his empathetic, patient-centered approach.',
      specialties: ['Heart Failure', 'Interventional Cardiology', 'Preventive Cardiology'],
      education: 'University of Ghana Medical School – MBChB, Cardiovascular Medicine',
      availableDays: ['Monday', 'Tuesday', 'Wednesday', 'Friday'],
      availableTimes: ['09:00 AM', '10:30 AM', '11:00 AM', '01:30 PM', '02:00 PM', '04:30 PM'],
    ),
    const Doctor(
      id: 'doc_002',
      name: 'Dr. Ama Serwaa',
      specialty: 'Pediatric Specialist',
      hospital: "Children's Wellness Lab",
      location: 'Independence Ave, Accra',
      imageUrl: 'https://ui-avatars.com/api/?name=Ama+Serwaa&background=006e2d&color=fff&size=200',
      rating: 4.8,
      reviewCount: 98,
      yearsExperience: 8,
      consultationFee: 200.00,
      isAvailable: true,
      about: 'Dr. Ama Serwaa specializes in pediatric care with a focus on preventive health and developmental assessments. She provides comprehensive care for children from newborns to adolescents.',
      specialties: ['Child Development', 'Vaccinations', 'Pediatric Nutrition'],
      education: 'KNUST Medical School – MBChB, Pediatrics & Child Health',
      availableDays: ['Monday', 'Wednesday', 'Thursday', 'Saturday'],
      availableTimes: ['08:00 AM', '09:30 AM', '10:00 AM', '11:30 AM', '02:00 PM'],
    ),
    const Doctor(
      id: 'doc_003',
      name: 'Dr. Kofi Adu',
      specialty: 'General Practitioner',
      hospital: 'Kaneshie Polyclinic',
      location: 'Kaneshie, Accra',
      imageUrl: 'https://ui-avatars.com/api/?name=Kofi+Adu&background=004e69&color=fff&size=200',
      rating: 4.7,
      reviewCount: 75,
      yearsExperience: 5,
      consultationFee: 150.00,
      isAvailable: true,
      about: 'Dr. Kofi Adu is a dedicated General Practitioner providing holistic primary care services. He manages a wide range of acute and chronic conditions for patients of all ages.',
      specialties: ['Primary Care', 'Chronic Disease Management', 'Minor Surgery'],
      education: 'University of Ghana Medical School – MBChB, General Medicine',
      availableDays: ['Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'],
      availableTimes: ['08:30 AM', '10:00 AM', '11:30 AM', '01:00 PM', '03:30 PM', '05:00 PM'],
    ),
    const Doctor(
      id: 'doc_004',
      name: 'Dr. Efua Asante',
      specialty: 'Dermatologist',
      hospital: 'Korle-Bu Teaching Hospital',
      location: 'Korle-Bu, Accra',
      imageUrl: 'https://ui-avatars.com/api/?name=Efua+Asante&background=9c27b0&color=fff&size=200',
      rating: 4.6,
      reviewCount: 64,
      yearsExperience: 7,
      consultationFee: 280.00,
      isAvailable: false,
      about: 'Dr. Efua Asante is a skilled dermatologist managing skin disorders including eczema, psoriasis, acne, and skin cancer screening for patients across Ghana.',
      specialties: ['Acne Treatment', 'Skin Cancer Screening', 'Eczema & Psoriasis'],
      education: 'University of Ghana Medical School – MBChB, Dermatology',
      availableDays: ['Monday', 'Thursday'],
      availableTimes: ['10:00 AM', '12:00 PM', '03:00 PM'],
    ),
  ];

  Color get avatarColor {
    final colors = [
      const Color(0xFF005EB8),
      const Color(0xFF006E2D),
      const Color(0xFF004E69),
      const Color(0xFF9C27B0),
    ];
    return colors[id.hashCode % colors.length];
  }
}

class DoctorReview {
  final String id;
  final String doctorId;
  final String patientName;
  final String patientInitials;
  final double rating;
  final String comment;
  final DateTime date;

  const DoctorReview({
    required this.id,
    required this.doctorId,
    required this.patientName,
    required this.patientInitials,
    required this.rating,
    required this.comment,
    required this.date,
  });

  static List<DoctorReview> sampleReviewsFor(String doctorId) => [
    DoctorReview(
      id: 'rev_001',
      doctorId: doctorId,
      patientName: 'Ama Abena',
      patientInitials: 'AA',
      rating: 5.0,
      comment: 'Dr. Mensah explained everything so clearly. I felt heard and cared for throughout the entire consultation. Highly recommended!',
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
    DoctorReview(
      id: 'rev_002',
      doctorId: doctorId,
      patientName: 'Kwame Boateng',
      patientInitials: 'KB',
      rating: 5.0,
      comment: 'Excellent doctor. Very thorough and professional. The wait time was short and the staff were friendly.',
      date: DateTime.now().subtract(const Duration(days: 7)),
    ),
    DoctorReview(
      id: 'rev_003',
      doctorId: doctorId,
      patientName: 'Abena Osei',
      patientInitials: 'AO',
      rating: 4.0,
      comment: 'Good experience overall. The doctor was knowledgeable and took time to answer all my questions.',
      date: DateTime.now().subtract(const Duration(days: 14)),
    ),
  ];
}
