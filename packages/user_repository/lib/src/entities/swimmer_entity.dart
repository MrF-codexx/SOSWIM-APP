import 'package:cloud_firestore/cloud_firestore.dart';

class SwimmerEntity {
  final String swimmerId;
  final String email;
  final String fullName;
  final DateTime dateOfBirth;
  final String gender;
  final String? swimmingLevel;
  final String? medicalNotes;
  final String? emergencyContactPhone;
  final DateTime createdAtUtc;

  const SwimmerEntity({
    required this.swimmerId,
    required this.email,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    this.swimmingLevel,
    this.medicalNotes,
    this.emergencyContactPhone,
    required this.createdAtUtc,
  });

  Map<String, Object?> toDocument() {
    return {
      'SwimmerId': swimmerId,
      'Email': email,
      'FullName': fullName,
      'DateOfBirth': Timestamp.fromDate(dateOfBirth),
      'Gender': gender,
      'SwimmingLevel': swimmingLevel,
      'MedicalNotes': medicalNotes,
      'EmergencyContactPhone': emergencyContactPhone,
      'CreatedAtUtc': Timestamp.fromDate(createdAtUtc),
    };
  }

  static DateTime _parseDate(dynamic value, {DateTime? fallback}) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    if (value is String) {
      return DateTime.tryParse(value)?.toUtc() ?? fallback ?? DateTime.now().toUtc();
    }
    return fallback ?? DateTime.now().toUtc();
  }

  static SwimmerEntity fromDocument(Map<String, dynamic> document) {
    return SwimmerEntity(
      swimmerId: (document['SwimmerId'] ?? document['userId'] ?? '') as String,
      email: (document['Email'] ?? document['email'] ?? '') as String,
      fullName: (document['FullName'] ?? document['name'] ?? '') as String,
      dateOfBirth: _parseDate(document['DateOfBirth']),
      gender: (document['Gender'] ?? '') as String,
      swimmingLevel: document['SwimmingLevel'] as String?,
      medicalNotes: document['MedicalNotes'] as String?,
      emergencyContactPhone: document['EmergencyContactPhone'] as String?,
      createdAtUtc: _parseDate(document['CreatedAtUtc']),
    );
  }
}
