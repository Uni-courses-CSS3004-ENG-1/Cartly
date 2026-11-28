import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({this.delay = const Duration(seconds: 2)})
    : super(const AuthInitial());

  static const demoEmail = 'student@narxoz.kz';
  static const demoPassword = '123456';

  final Duration delay;

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    await Future.delayed(delay);

    email = email.trim().toLowerCase();

    if (email.isEmpty || password.isEmpty) {
      emit(const AuthError('Please enter your email and password'));
    } else if (!email.contains('@')) {
      emit(const AuthError('Please enter a valid email'));
    } else if (email != demoEmail || password != demoPassword) {
      emit(const AuthError('Wrong email or password'));
    } else {
      emit(AuthSuccess(username: email.split('@').first, email: email));
    }
  }

  void logout() => emit(const AuthInitial());
}
