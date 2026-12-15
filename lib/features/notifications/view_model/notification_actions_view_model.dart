import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../review/view_model/review_providers.dart';

/// The "ViewModel" of the Notifications screen: marks a note done or open.
class NotificationActionsViewModel extends Notifier<String?> {
  /// The state is an error message, or null when all is well.
  @override
  String? build() => null;

  Future<void> setDone(String id, {required bool done}) async {
    try {
      await ref
          .read(reviewRepositoryProvider)
          .setSuggestionStatus(id, done ? 'done' : 'open');
      state = null;
    } catch (_) {
      state = 'Could not update this note. Please try again.';
    }
  }
}

final notificationActionsProvider =
    NotifierProvider<NotificationActionsViewModel, String?>(
  NotificationActionsViewModel.new,
);
