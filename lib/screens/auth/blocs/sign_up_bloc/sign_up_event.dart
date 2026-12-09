part of 'sign_up_bloc.dart';

sealed class SignUpEvent extends Equatable {
  const SignUpEvent();

  @override
  List<Object> get props => [];
}

class SignupRequired extends SignUpEvent {
  final Swimmer swimmer;
  final String password;

  const SignupRequired(this.swimmer, this.password);

  @override
  List<Object> get props => [swimmer, password];
}
