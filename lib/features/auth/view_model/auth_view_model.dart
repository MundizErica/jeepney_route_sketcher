import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/utils/validators.dart';
import 'auth_providers.dart';

class AuthState {
  const AuthState({this.isBusy = false, this.error});

  final bool isBusy;
  final String? error;
}

/// The "ViewModel" for Sign up, Log in, Forgot password and Log out.
/// It checks the input, calls the repository, and keeps any error message in
/// [AuthState.error]. Each action returns true on success.
class AuthViewModel extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String confirmation,
  }) {
    return _run(() async {
      final problem = AuthValidators.name(name) ??
          AuthValidators.email(email) ??
          AuthValidators.password(password) ??
          AuthValidators.confirm(password, confirmation);
      if (problem != null) throw AuthException(problem);
      await ref
          .read(authRepositoryProvider)
          .signUp(name: name, email: email, password: password);
    });
  }

  Future<bool> logIn({required String email, required String password}) {
    return _run(() async {
      final problem = AuthValidators.email(email) ??
          AuthValidators.passwordNotEmpty(password);
      if (problem != null) throw AuthException(problem);
      await ref
          .read(authRepositoryProvider)
          .logIn(email: email, password: password);
    });
  }

  Future<bool> sendPasswordReset(String email) {
    return _run(() async {
      final problem = AuthValidators.email(email);
      if (problem != null) throw AuthException(problem);
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
    });
  }

  Future<void> logOut() => ref.read(authRepositoryProvider).logOut();

  Future<bool> _run(Future<void> Function() action) async {
    state = const AuthState(isBusy: true);
    try {
      await action();
      state = const AuthState();
      return true;
    } on AuthException catch (e) {
      state = AuthState(error: e.message);
    } catch (_) {
      state = const AuthState(
        error: 'Something went wrong. Please try again.',
      );
    }
    return false;
  }
}

final authViewModelProvider = NotifierProvider<AuthViewModel, AuthState>(
  AuthViewModel.new,
);
