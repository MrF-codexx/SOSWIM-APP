import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';

import '../user_repository.dart';

class _PredefinedLifeguard {
  final Lifeguard profile;
  final String password;

  const _PredefinedLifeguard({
    required this.profile,
    required this.password,
  });
}

class FirebaseUserRepo implements UserRepository {
  final FirebaseAuth _firebaseAuth;
  final CollectionReference<Map<String, dynamic>> swimmersCollection =
      FirebaseFirestore.instance.collection('swimmers');

  final BehaviorSubject<Lifeguard?> _lifeguardSubject =
      BehaviorSubject<Lifeguard?>.seeded(null);

  /// Administrator-provisioned lifeguard accounts (login only, no self-registration).
  static final List<_PredefinedLifeguard> _lifeguardAccounts = [
    _PredefinedLifeguard(
      profile: Lifeguard(
        lifeguardId: 'lg-001',
        fullName: 'Ahmed Hassan',
        email: 'lifeguard1@soswim.com',
        phoneNumber: '+20 100 123 4567',
        isActive: true,
        createdAtUtc: DateTime.utc(2026, 1, 1),
      ),
      password: 'Lifeguard123!',
    ),
    _PredefinedLifeguard(
      profile: Lifeguard(
        lifeguardId: 'lg-002',
        fullName: 'Sara Ali',
        email: 'lifeguard2@soswim.com',
        phoneNumber: '+20 101 987 6543',
        isActive: true,
        createdAtUtc: DateTime.utc(2026, 1, 1),
      ),
      password: 'Lifeguard123!',
    ),
  ];

  FirebaseUserRepo({
    FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Stream<AuthUser> get user {
    return Rx.combineLatest2<Lifeguard?, User?, ({Lifeguard? lg, User? fb})>(
      _lifeguardSubject.stream,
      _firebaseAuth.authStateChanges(),
      (lg, fb) => (lg: lg, fb: fb),
    ).switchMap((pair) {
      if (pair.lg != null) {
        return Stream.value(AuthUser.lifeguard(pair.lg!));
      }
      final firebaseUser = pair.fb;
      if (firebaseUser == null) {
        return Stream.value(AuthUser.empty);
      }
      return swimmersCollection.doc(firebaseUser.uid).snapshots().map((doc) {
        final data = doc.data();
        if (!doc.exists || data == null) {
          return AuthUser.empty;
        }
        return AuthUser.swimmer(
          Swimmer.fromEntity(SwimmerEntity.fromDocument(data)),
        );
      });
    });
  }

  @override
  Future<void> signIn(String email, String password) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      for (final account in _lifeguardAccounts) {
        if (account.profile.email.toLowerCase() == normalizedEmail) {
          if (account.password == password && account.profile.isActive) {
            if (_firebaseAuth.currentUser != null) {
              await _firebaseAuth.signOut();
            }
            _lifeguardSubject.add(account.profile);
            return;
          }
          throw Exception('Invalid lifeguard credentials');
        }
      }

      _lifeguardSubject.add(null);
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<Swimmer> signUp(Swimmer swimmer, String password) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: swimmer.email.trim(),
        password: password,
      );
      swimmer.swimmerId = credential.user!.uid;
      return swimmer;
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<void> logOut() async {
    _lifeguardSubject.add(null);
    await _firebaseAuth.signOut();
  }

  @override
  Future<void> setSwimmerData(Swimmer swimmer) async {
    try {
      await swimmersCollection
          .doc(swimmer.swimmerId)
          .set(swimmer.toEntity().toDocument());
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<void> updateSwimmerData(Swimmer swimmer) async {
    try {
      await swimmersCollection
          .doc(swimmer.swimmerId)
          .update(swimmer.toEntity().toDocument());
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }
}
