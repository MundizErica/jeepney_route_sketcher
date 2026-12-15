import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/view_model/auth_providers.dart';
import '../model/saved_repository.dart';

/// Which saved-routes repository the app uses. main.dart sets it when the app
/// starts (Firestore normally). Tests set it to an in-memory repository.
final savedRepositoryProvider = Provider<SavedRepository>(
  (ref) => throw UnimplementedError(
    'savedRepositoryProvider must be overridden in main.dart or in a test.',
  ),
);

/// The ids of the routes the signed-in user saved. Empty when logged out.
final savedIdsProvider = StreamProvider<Set<String>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(<String>{});
  return ref.watch(savedRepositoryProvider).watchSavedIds(user.uid);
});
