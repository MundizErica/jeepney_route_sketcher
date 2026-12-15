import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/utils/validators.dart';
import '../../auth/view_model/auth_providers.dart';
import '../../consent/view_model/consent_providers.dart';
import '../../reports/view_model/report_providers.dart';
import '../../review/view_model/review_providers.dart';
import '../../routes/view_model/route_providers.dart';
import '../../saved/view_model/saved_providers.dart';

class ProfileState {
  const ProfileState({this.isBusy = false, this.error});

  final bool isBusy;
  final String? error;
}

/// The "ViewModel" for the account pages: change the name, copy my data,
/// and delete my account. Every failure becomes a message in
/// [ProfileState.error]. The actions return true (or the data) on success.
class ProfileViewModel extends Notifier<ProfileState> {
  @override
  ProfileState build() => const ProfileState();

  /// Clears an old error. Called when a profile page opens.
  void reset() => state = const ProfileState();

  // ---- Change the name ----
  Future<bool> updateName(String name) {
    return _run(() async {
      final problem = AuthValidators.name(name);
      if (problem != null) throw AuthException(problem);
      final auth = ref.read(authRepositoryProvider);
      final user = auth.currentUser;
      if (user == null) throw const AuthException('Please log in again.');

      await auth.updateDisplayName(name);

      // Keep "Added by" on this user's routes in step with the new name.
      // This is a nice-to-have, so a failure here does not undo the new name.
      try {
        await ref
            .read(routeRepositoryProvider)
            .renameAuthor(user.uid, name.trim());
      } catch (_) {}
    });
  }

  // ---- Copy my data (RA 10173: right to access) ----
  /// Returns everything the app stores about the user as readable text,
  /// or null if something went wrong (see [ProfileState.error]).
  Future<String?> exportMyData() async {
    state = const ProfileState(isBusy: true);
    try {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) throw const AuthException('Please log in again.');

      final all = await ref.read(routeRepositoryProvider).watchAll().first;
      final mine = all.where((r) => r.authorId == user.uid);
      final saved =
          await ref.read(savedRepositoryProvider).watchSavedIds(user.uid).first;
      final consent =
          await ref.read(consentRepositoryProvider).watchConsent(user.uid).first;
      final review = ref.read(reviewRepositoryProvider);
      final verified = await review.verifiedRouteIdsBy(user.uid);
      final suggestions = await review.suggestionsBy(user.uid);
      final reportRepo = ref.read(reportRepositoryProvider);
      final reports = await reportRepo.reportsBy(user.uid);
      final feedback = await reportRepo.feedbackBy(user.uid);

      final data = {
        'exportedAt': DateTime.now().toIso8601String(),
        'account': {
          'id': user.uid,
          'email': user.email,
          'name': user.displayName,
        },
        'routesYouAdded': [
          for (final r in mine) {'id': r.id, ...r.toMap()},
        ],
        'privacyConsent': consent?.toMap(),
        'savedRouteIds': saved.toList()..sort(),
        'routesYouVerified': verified.toList()..sort(),
        'suggestionsYouSent': [
          for (final s in suggestions) {'id': s.id, ...s.toMap()},
        ],
        'reportsYouSent': [
          for (final r in reports) {'id': r.id, ...r.toMap()},
        ],
        'feedbackYouSent': [
          for (final f in feedback) {'id': f.id, ...f.toMap()},
        ],
      };
      state = const ProfileState();
      return const JsonEncoder.withIndent('  ').convert(data);
    } on AuthException catch (e) {
      state = ProfileState(error: e.message);
    } on RouteRepositoryException catch (e) {
      state = ProfileState(error: e.message);
    } catch (_) {
      state = const ProfileState(
        error: 'Something went wrong. Please try again.',
      );
    }
    return null;
  }

  // ---- Delete my account and data (RA 10173: right to erasure) ----
  Future<bool> deleteAccount(String password) {
    return _run(() async {
      if (password.isEmpty) {
        throw const AuthException('Enter your password to confirm.');
      }
      final auth = ref.read(authRepositoryProvider);
      final user = auth.currentUser;
      if (user == null) throw const AuthException('Please log in again.');

      // 1. Check the password first, so a wrong password deletes nothing.
      await auth.reauthenticate(password);
      // 2. Delete the data while the user is still logged in.
      await ref.read(routeRepositoryProvider).deleteByAuthor(user.uid);
      await ref.read(savedRepositoryProvider).deleteAll(user.uid);
      await ref.read(reviewRepositoryProvider).deleteAllBy(user.uid);
      await ref.read(reportRepositoryProvider).deleteAllBy(user.uid);
      await ref.read(consentRepositoryProvider).delete(user.uid);
      // 3. Delete the account. The router then sends the user to Log in.
      await auth.deleteAccount();
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const ProfileState(isBusy: true);
    try {
      await action();
      state = const ProfileState();
      return true;
    } on AuthException catch (e) {
      state = ProfileState(error: e.message);
    } on RouteRepositoryException catch (e) {
      state = ProfileState(error: e.message);
    } catch (_) {
      state = const ProfileState(
        error: 'Something went wrong. Please try again.',
      );
    }
    return false;
  }
}

final profileViewModelProvider =
    NotifierProvider<ProfileViewModel, ProfileState>(ProfileViewModel.new);
