import '../entities/entities.dart';

class Swimmer {
  String swimmerId;
  final String email;
  final String fullName;
  final DateTime dateOfBirth;
  final String gender;
  final String? swimmingLevel;
  final String? medicalNotes;
  final String? emergencyContactPhone;
  final DateTime createdAtUtc;

  Swimmer({
    required this.swimmerId,
    required this.email,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    this.swimmingLevel,
    this.medicalNotes,
    this.emergencyContactPhone,
    DateTime? createdAtUtc,
  }) : createdAtUtc = createdAtUtc ?? DateTime.now().toUtc();

  static final empty = Swimmer(
    swimmerId: '',
    email: '',
    fullName: '',
    dateOfBirth: DateTime.utc(2000, 1, 1),
    gender: '',
    createdAtUtc: DateTime.utc(2000, 1, 1),
  );

  bool get isEmpty => swimmerId.isEmpty;

  Swimmer copyWith({
    String? swimmerId,
    String? email,
    String? fullName,
    DateTime? dateOfBirth,
    String? gender,
    String? swimmingLevel,
    String? medicalNotes,
    String? emergencyContactPhone,
    DateTime? createdAtUtc,
  }) {
    return Swimmer(
      swimmerId: swimmerId ?? this.swimmerId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      swimmingLevel: swimmingLevel ?? this.swimmingLevel,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    );
  }

  SwimmerEntity toEntity() {
    return SwimmerEntity(
      swimmerId: swimmerId,
      email: email,
      fullName: fullName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      swimmingLevel: swimmingLevel,
      medicalNotes: medicalNotes,
      emergencyContactPhone: emergencyContactPhone,
      createdAtUtc: createdAtUtc,
    );
  }

  static Swimmer fromEntity(SwimmerEntity entity) {
    return Swimmer(
      swimmerId: entity.swimmerId,
      email: entity.email,
      fullName: entity.fullName,
      dateOfBirth: entity.dateOfBirth,
      gender: entity.gender,
      swimmingLevel: entity.swimmingLevel,
      medicalNotes: entity.medicalNotes,
      emergencyContactPhone: entity.emergencyContactPhone,
      createdAtUtc: entity.createdAtUtc,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Swimmer &&
        other.swimmerId == swimmerId &&
        other.email == email &&
        other.fullName == fullName &&
        other.dateOfBirth == dateOfBirth &&
        other.gender == gender &&
        other.swimmingLevel == swimmingLevel &&
        other.medicalNotes == medicalNotes &&
        other.emergencyContactPhone == emergencyContactPhone &&
        other.createdAtUtc == createdAtUtc;
  }

  @override
  int get hashCode => Object.hash(
        swimmerId,
        email,
        fullName,
        dateOfBirth,
        gender,
        swimmingLevel,
        medicalNotes,
        emergencyContactPhone,
        createdAtUtc,
      );

  @override
  String toString() {
    return 'Swimmer(swimmerId: $swimmerId, email: $email, fullName: $fullName)';
  }
}
