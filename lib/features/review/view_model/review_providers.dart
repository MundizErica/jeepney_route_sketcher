import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/view_model/auth_providers.dart';
import '../model/review_repository.dart';
import '../model/route_suggestion.dart';

/// Which review repository the app uses. main.dart sets it when the app
/// starts (Firestore normally). Tests set it to an in-memory repository.
final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => throw UnimplementedError(
    'reviewRepositoryProvider must be overridden in main.dart or in a test.',
  ),
);

/// The ids of the riders who verified a route. The key is the route id.
final verifiersProvider = StreamProvider.family<Set<String>, String>(
  (ref, routeId) => ref.watch(reviewRepositoryProvider).watchVerifiers(routeId),
);

/// The suggestions for a route, for the person who added it.
/// Empty when nobody is logged in.
final suggestionsProvider = StreamProvider.family<List<RouteSuggestion>, String>(
  (ref, routeId) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return Stream.value(const <RouteSuggestion>[]);
    return ref
        .watch(reviewRepositoryProvider)
        .watchSuggestions(routeId: routeId, ownerId: user.uid);
  },
);

/// Every suggestion riders sent about the routes of the logged-in user.
/// This is the Notifications inbox. Empty when nobody is logged in.
final myInboxProvider = StreamProvider<List<RouteSuggestion>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const <RouteSuggestion>[]);
  return ref.watch(reviewRepositoryProvider).watchSuggestionsForOwner(user.uid);
});

/// How many suggestions are still open (the number on the bell).
final openInboxCountProvider = Provider<int>((ref) {
  final list = ref.watch(myInboxProvider).valueOrNull ?? const [];
  return list.where((s) => s.isOpen).length;
});
