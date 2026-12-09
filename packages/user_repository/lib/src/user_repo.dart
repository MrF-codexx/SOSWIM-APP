import 'models/models.dart';

abstract class UserRepository {
  Stream<AuthUser> get user;

  Future<Swimmer> signUp(Swimmer swimmer, String password);

  Future<void> setSwimmerData(Swimmer swimmer);

  Future<void> updateSwimmerData(Swimmer swimmer);

  Future<void> signIn(String email, String password);

  Future<void> logOut();
}
