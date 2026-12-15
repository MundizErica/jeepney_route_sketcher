import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/view_model/auth_providers.dart';
import '../model/consent_record.dart';
import '../model/consent_repository.dart';

/// Which consent repository the app uses. main.dart sets it when the app
/// starts (Firestore normally). Tests set it to an in-memory repository.
final consentRepositoryProvider = Provider<ConsentRepository>(
  (ref) => throw UnimplementedError(
    'consentRepositoryProvider must be overridden in main.dart or in a test.',
  ),
);

/// The signed-in user's consent record. null when there is none yet, and
/// also null when nobody is logged in.
final consentProvider = StreamProvider<ConsentRecord?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref.watch(consentRepositoryProvider).watchConsent(user.uid);
});

/// Where a logged-in user must go because of consent, or null for "stay".
///  - No consent for the current notice  -> the Privacy consent screen.
///  - Consent given, but on that screen   -> Home.
/// While the record is still loading nothing happens, so the user is not
/// sent to the consent screen by mistake.
String? consentRedirect({
  required bool isLoading,
  required ConsentRecord? record,
  required String path,
}) {
  if (isLoading) return null;
  final hasConsent = record?.version == privacyNoticeVersion;
  if (!hasConsent && path != '/consent') return '/consent';
  if (hasConsent && path == '/consent') return '/home';
  return null;
}
