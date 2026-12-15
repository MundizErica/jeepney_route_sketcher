import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/app_exceptions.dart';
import 'app_user.dart';
import 'auth_repository.dart';

/// Accounts in Firebase Authentication (Email/Password).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  AppUser? _toAppUser(User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  // userChanges also fires when the display name is saved after sign up.
  @override
  Stream<AppUser?> authStateChanges() => _auth.userChanges().map(_toAppUser);

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user!.updateDisplayName(name.trim());
      await credential.user!.reload();
      return _toAppUser(_auth.currentUser)!;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_friendly(error));
    } catch (_) {
      throw const AuthException('Something went wrong. Please try again.');
    }
  }

  @override
  Future<AppUser> logIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _toAppUser(credential.user)!;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_friendly(error));
    } catch (_) {
      throw const AuthException('Something went wrong. Please try again.');
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      // Do not reveal whether an email has an account.
      if (error.code == 'user-not-found') return;
      throw AuthException(_friendly(error));
    } catch (_) {
      throw const AuthException('Something went wrong. Please try again.');
    }
  }

  @override
  Future<void> logOut() => _auth.signOut();

  @override
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('Please log in again.');
    try {
      await user.updateDisplayName(name.trim());
      await user.reload();
    } on FirebaseAuthException catch (error) {
      throw AuthException(_friendly(error));
    } catch (_) {
      throw const AuthException('Something went wrong. Please try again.');
    }
  }

  @override
  Future<void> reauthenticate(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthException('Please log in again.');
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } on FirebaseAuthException catch (error) {
      if (error.code == 'wrong-password' || error.code == 'invalid-credential') {
        throw const AuthException('That password is not correct.');
      }
      throw AuthException(_friendly(error));
    } catch (_) {
      throw const AuthException('Something went wrong. Please try again.');
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('Please log in again.');
    try {
      await user.delete();
    } on FirebaseAuthException catch (error) {
      throw AuthException(_friendly(error));
    } catch (_) {
      throw const AuthException('Something went wrong. Please try again.');
    }
  }

  /// Turns a Firebase error code into a message a user can understand.
  String _friendly(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'That email does not look right.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'That password is too weak. Use at least 8 characters.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'requires-recent-login':
        return 'For your safety, please log out, log in again, and try again.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not turned on in Firebase yet.';
      default:
        return 'Something went wrong (${error.code}). Please try again.';
    }
  }
}
