// lib/models/patient_model.dart
class Patient {
  final String id;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String dateOfBirth;   // DD/MM/YYYY
  final String gender;
  final String bloodGroup;
  final String emergencyContact;
  final String? profileImagePath;
  final DateTime createdAt;

  Patient({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    required this.dateOfBirth,
    required this.gender,
    required this.bloodGroup,
    required this.emergencyContact,
    this.profileImagePath,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';
  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}';

  factory Patient.empty() => Patient(
        id: '',
        firstName: '',
        lastName: '',
        phoneNumber: '',
        email: '',
        dateOfBirth: '',
        gender: 'Male',
        bloodGroup: 'O+',
        emergencyContact: '',
        createdAt: DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
        'email': email,
        'dateOfBirth': dateOfBirth,
        'gender': gender,
        'bloodGroup': bloodGroup,
        'emergencyContact': emergencyContact,
        'profileImagePath': profileImagePath,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
        id: json['id'] as String,
        firstName: json['firstName'] as String,
        lastName: json['lastName'] as String,
        phoneNumber: json['phoneNumber'] as String,
        email: json['email'] as String,
        dateOfBirth: json['dateOfBirth'] as String,
        gender: json['gender'] as String,
        bloodGroup: json['bloodGroup'] as String,
        emergencyContact: json['emergencyContact'] as String,
        profileImagePath: json['profileImagePath'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Patient copyWith({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? email,
    String? dateOfBirth,
    String? gender,
    String? bloodGroup,
    String? emergencyContact,
    String? profileImagePath,
  }) =>
      Patient(
        id: id,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        email: email ?? this.email,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        gender: gender ?? this.gender,
        bloodGroup: bloodGroup ?? this.bloodGroup,
        emergencyContact: emergencyContact ?? this.emergencyContact,
        profileImagePath: profileImagePath ?? this.profileImagePath,
        createdAt: createdAt,
      );
}
