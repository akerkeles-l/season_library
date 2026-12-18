import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../utils/validators.dart';

// ---------------------------------------------------------------------------
// LW12: authentication with a Cubit.
//
// This is a UNIVERSITY DEMONSTRATION login, not real security: the only
// accepted account is written in this file and nothing is sent to a server.
// ---------------------------------------------------------------------------

// ----- States -----

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  const AuthSuccess({required this.username, required this.email});

  final String username;
  final String email;

  @override
  List<Object?> get props => [username, email];
}

class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

// ----- Cubit -----

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({this.loginDelay = const Duration(milliseconds: 1200)})
      : super(const AuthInitial());

  /// Simulated waiting time of a "server". Tests pass Duration.zero.
  final Duration loginDelay;

  static const String demoEmail = 'student@narxoz.kz';
  static const String demoPassword = '123456';
  static const String demoUsername = 'Student';

  Future<void> login(String email, String password) async {
    final cleanEmail = email.trim();

    // 1. Validate the input (same rules as the form).
    final problem = Validators.email(cleanEmail) ?? Validators.password(password);
    if (problem != null) {
      emit(AuthError(problem));
      return;
    }

    // 2. Loading + a short fake delay.
    emit(const AuthLoading());
    await Future<void>.delayed(loginDelay);

    // 3. Check the demo credentials.
    if (cleanEmail.toLowerCase() == demoEmail && password == demoPassword) {
      emit(const AuthSuccess(username: demoUsername, email: demoEmail));
    } else {
      emit(const AuthError('Wrong email or password.'));
    }
  }

  void logout() => emit(const AuthInitial());
}
