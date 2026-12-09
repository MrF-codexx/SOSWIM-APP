import '../entities/entities.dart';

class Lifeguard {
  final String lifeguardId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final bool isActive;
  final DateTime createdAtUtc;

  const Lifeguard({
    required this.lifeguardId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.isActive = true,
    required this.createdAtUtc,
  });

  static final empty = Lifeguard(
    lifeguardId: '',
    fullName: '',
    email: '',
    phoneNumber: '',
    isActive: false,
    createdAtUtc: DateTime.utc(2000, 1, 1),
  );

  bool get isEmpty => lifeguardId.isEmpty;

  LifeguardEntity toEntity() {
    return LifeguardEntity(
      lifeguardId: lifeguardId,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      isActive: isActive,
      createdAtUtc: createdAtUtc,
    );
  }

  static Lifeguard fromEntity(LifeguardEntity entity) {
    return Lifeguard(
      lifeguardId: entity.lifeguardId,
      fullName: entity.fullName,
      email: entity.email,
      phoneNumber: entity.phoneNumber,
      isActive: entity.isActive,
      createdAtUtc: entity.createdAtUtc,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Lifeguard &&
        other.lifeguardId == lifeguardId &&
        other.fullName == fullName &&
        other.email == email &&
        other.phoneNumber == phoneNumber &&
        other.isActive == isActive &&
        other.createdAtUtc == createdAtUtc;
  }

  @override
  int get hashCode => Object.hash(
        lifeguardId,
        fullName,
        email,
        phoneNumber,
        isActive,
        createdAtUtc,
      );
}
