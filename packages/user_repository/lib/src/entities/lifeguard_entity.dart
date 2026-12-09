import 'package:cloud_firestore/cloud_firestore.dart';

class LifeguardEntity {
  final String lifeguardId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final bool isActive;
  final DateTime createdAtUtc;

  const LifeguardEntity({
    required this.lifeguardId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.isActive,
    required this.createdAtUtc,
  });

  Map<String, Object?> toDocument() {
    return {
      'LifeguardId': lifeguardId,
      'FullName': fullName,
      'Email': email,
      'PhoneNumber': phoneNumber,
      'IsActive': isActive,
      'CreatedAtUtc': Timestamp.fromDate(createdAtUtc),
    };
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    if (value is String) {
      return DateTime.tryParse(value)?.toUtc() ?? DateTime.now().toUtc();
    }
    return DateTime.now().toUtc();
  }

  static LifeguardEntity fromDocument(Map<String, dynamic> document) {
    return LifeguardEntity(
      lifeguardId: (document['LifeguardId'] ?? '') as String,
      fullName: (document['FullName'] ?? '') as String,
      email: (document['Email'] ?? '') as String,
      phoneNumber: (document['PhoneNumber'] ?? '') as String,
      isActive: (document['IsActive'] ?? true) as bool,
      createdAtUtc: _parseDate(document['CreatedAtUtc']),
    );
  }
}
