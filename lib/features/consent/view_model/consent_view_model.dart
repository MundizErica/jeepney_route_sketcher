import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../auth/view_model/auth_providers.dart';
import '../model/consent_record.dart';
import 'consent_providers.dart';

class ConsentState {
  const ConsentState({this.isBusy = false, this.error});

  final bool isBusy;
  final String? error;
}

/// The "ViewModel" of the Privacy consent screen.
class ConsentViewModel extends Notifier<ConsentState> {
  @override
  ConsentState build() => const ConsentState();

  /// Saves that the user accepted the notice. The router then opens Home.
  Future<bool> accept() async {
    state = const ConsentState(isBusy: true);
    try {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) throw const AuthException('Please log in again.');
      await ref
          .read(consentRepositoryProvider)
          .accept(user.uid, privacyNoticeVersion);
      state = const ConsentState();
      return true;
    } on AuthException catch (e) {
      state = ConsentState(error: e.message);
    } on RouteRepositoryException catch (e) {
      state = ConsentState(error: e.message);
    } catch (_) {
      state = const ConsentState(
        error: 'Something went wrong. Please try again.',
      );
    }
    return false;
  }

  /// "Decline": the app cannot be used without consent, so log out.
  Future<void> declineAndLogOut() => ref.read(authRepositoryProvider).logOut();
}

final consentViewModelProvider =
    NotifierProvider<ConsentViewModel, ConsentState>(ConsentViewModel.new);
