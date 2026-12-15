import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../auth/view_model/auth_providers.dart';
import 'saved_providers.dart';

/// The "ViewModel" for the heart button. The state is true while a save or
/// un-save is running, so a double tap does not send two requests.
class SavedActionsViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  /// Saves the route if it is not saved yet, or removes it if it is.
  /// Returns null on success, or a message that is safe to show to the user.
  Future<String?> toggle(String routeId) async {
    if (state) return null; // already working on one
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return 'Please log in to save routes.';

    final isSaved =
        (ref.read(savedIdsProvider).valueOrNull ?? <String>{}).contains(routeId);
    final repository = ref.read(savedRepositoryProvider);

    state = true;
    try {
      if (isSaved) {
        await repository.unsave(user.uid, routeId);
      } else {
        await repository.save(user.uid, routeId);
      }
      return null;
    } on RouteRepositoryException catch (error) {
      return error.message;
    } catch (_) {
      return 'Could not update your saved routes. Please try again.';
    } finally {
      state = false;
    }
  }
}

final savedActionsProvider =
    NotifierProvider<SavedActionsViewModel, bool>(SavedActionsViewModel.new);
