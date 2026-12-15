import 'dart:async';

import '../../../core/errors/app_exceptions.dart';
import 'app_user.dart';

/// The only place that knows how accounts are handled.
/// ViewModels talk to this interface, never to Firebase directly.
abstract class AuthRepository {
  /// The signed-in user right now, or null.
  AppUser? get currentUser;

  /// Sends the current user, and again every time someone signs in or out.
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<AppUser> logIn({required String email, required String password});

  Future<void> sendPasswordReset(String email);

  Future<void> logOut();

  /// Changes the name shown in the app.
  Future<void> updateDisplayName(String name);

  /// Checks the password of the signed-in user again. Needed before
  /// something risky, like deleting the account.
  Future<void> reauthenticate(String password);

  /// Deletes the signed-in account for good.
  Future<void> deleteAccount();
}

class _Account {
  _Account(this.password, this.user);
  final String password;
  final AppUser user;
}

/// Accounts kept in memory. Used by unit tests, and as a fallback when
/// Firebase is not set up. Everything is lost when the app restarts.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({AppUser? signedIn}) : _current = signedIn;

  AppUser? _current;
  final Map<String, _Account> _accounts = {};
  final StreamController<AppUser?> _changes =
      StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _current;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _changes.stream;
  }

  void _setCurrent(AppUser? user) {
    _current = user;
    _changes.add(user);
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException('An account with this email already exists.');
    }
    final user = AppUser(
      uid: 'user-${_accounts.length + 1}',
      email: key,
      displayName: name.trim(),
    );
    _accounts[key] = _Account(password, user);
    _setCurrent(user);
    return user;
  }

  @override
  Future<AppUser> logIn({
    required String email,
    required String password,
  }) async {
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const AuthException('Wrong email or password.');
    }
    _setCurrent(account.user);
    return account.user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> logOut() async => _setCurrent(null);

  @override
  Future<void> updateDisplayName(String name) async {
    final user = _current;
    if (user == null) throw const AuthException('Please log in again.');
    final updated = AppUser(
      uid: user.uid,
      email: user.email,
      displayName: name.trim(),
    );
    final account = _accounts[user.email];
    if (account != null) _accounts[user.email] = _Account(account.password, updated);
    _setCurrent(updated);
  }

  @override
  Future<void> reauthenticate(String password) async {
    final user = _current;
    if (user == null) throw const AuthException('Please log in again.');
    final account = _accounts[user.email];
    // A user created with `signedIn:` has no stored password, so any works.
    if (account != null && account.password != password) {
      throw const AuthException('That password is not correct.');
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _current;
    if (user == null) throw const AuthException('Please log in again.');
    _accounts.remove(user.email);
    _setCurrent(null);
  }
}
