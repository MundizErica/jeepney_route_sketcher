import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../auth/view_model/auth_providers.dart';
import '../../routes/model/route_model.dart';
import '../model/route_suggestion.dart';
import 'review_providers.dart';

/// The "ViewModel" for verifying a route and sending a suggestion.
/// The state is true while something is being sent, so a double tap does
/// not send twice. Each action returns null on success, or a message that is
/// safe to show to the user.
class ReviewActionsViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  /// Verifies the route, or takes the verification back if it was given.
  Future<String?> toggleVerify(RouteModel route) {
    return _run(() async {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) return 'Please log in to verify a route.';
      if (route.authorId == user.uid) {
        return 'You added this route, so you cannot verify it.';
      }
      final repository = ref.read(reviewRepositoryProvider);
      final verifiers = await repository.watchVerifiers(route.id).first;
      if (verifiers.contains(user.uid)) {
        await repository.unverify(routeId: route.id, uid: user.uid);
      } else {
        await repository.verify(routeId: route.id, uid: user.uid);
      }
      return null;
    });
  }

  /// Sends a note to the person who added the route.
  Future<String?> suggest(RouteModel route, String type, String message) {
    return _run(() async {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) return 'Please log in to send a suggestion.';
      if (route.authorId == user.uid) {
        return 'This is your route. Use "Edit route" to change it.';
      }
      if (!suggestionTypes.containsKey(type)) {
        return 'Pick what is wrong with the route.';
      }
      final text = message.trim();
      if (text.length < 5) {
        return 'Tell us what is wrong (at least 5 characters).';
      }
      if (text.length > 300) return 'Use 300 characters or less.';

      await ref.read(reviewRepositoryProvider).submitSuggestion(
            RouteSuggestion(
              id: '',
              routeId: route.id,
              routeOwnerId: route.authorId,
              authorId: user.uid,
              authorName: user.shownName,
              type: type,
              message: text,
              createdAt: DateTime.now(),
            ),
          );
      return null;
    });
  }

  Future<String?> _run(Future<String?> Function() action) async {
    if (state) return null; // already working on one
    state = true;
    try {
      return await action();
    } on RouteRepositoryException catch (error) {
      return error.message;
    } catch (_) {
      return 'Something went wrong. Please try again.';
    } finally {
      state = false;
    }
  }
}

final reviewActionsProvider =
    NotifierProvider<ReviewActionsViewModel, bool>(ReviewActionsViewModel.new);
