import 'lifeguard.dart';
import 'swimmer.dart';

enum UserRole { swimmer, lifeguard }

class AuthUser {
  final UserRole? role;
  final Swimmer? swimmer;
  final Lifeguard? lifeguard;

  const AuthUser._({
    this.role,
    this.swimmer,
    this.lifeguard,
  });

  static const empty = AuthUser._();

  const AuthUser.swimmer(Swimmer swimmer)
      : this._(role: UserRole.swimmer, swimmer: swimmer);

  const AuthUser.lifeguard(Lifeguard lifeguard)
      : this._(role: UserRole.lifeguard, lifeguard: lifeguard);

  bool get isEmpty => role == null;
  bool get isSwimmer => role == UserRole.swimmer && swimmer != null;
  bool get isLifeguard => role == UserRole.lifeguard && lifeguard != null;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthUser &&
        other.role == role &&
        other.swimmer == swimmer &&
        other.lifeguard == lifeguard;
  }

  @override
  int get hashCode => Object.hash(role, swimmer, lifeguard);
}
