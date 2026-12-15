import 'dart:async';

import 'route_suggestion.dart';

/// The only place that knows how verifications and suggestions are stored.
///  - A verification means "I rode this route and it is still correct."
///    One rider can verify a route once.
///  - A suggestion is a note to the person who added the route.
abstract class ReviewRepository {
  /// The ids of the riders who verified this route. Updates live.
  Stream<Set<String>> watchVerifiers(String routeId);

  Future<void> verify({required String routeId, required String uid});

  Future<void> unverify({required String routeId, required String uid});

  Future<void> submitSuggestion(RouteSuggestion suggestion);

  /// The suggestions for one route. Only the route's owner may read them.
  Stream<List<RouteSuggestion>> watchSuggestions({
    required String routeId,
    required String ownerId,
  });

  /// Every suggestion about the routes this user added (newest first).
  /// This is the user's notification inbox.
  Stream<List<RouteSuggestion>> watchSuggestionsForOwner(String ownerId);

  /// Marks a suggestion as 'open' or 'done'. Only the route's owner may.
  Future<void> setSuggestionStatus(String id, String status);

  /// Used to copy a user's data.
  Future<List<RouteSuggestion>> suggestionsBy(String uid);
  Future<Set<String>> verifiedRouteIdsBy(String uid);

  /// Removes everything this user verified or suggested (account deletion).
  Future<void> deleteAllBy(String uid);
}

/// Kept in memory. Used by unit tests, and as a fallback when Firebase is not
/// set up. Everything is lost when the app restarts.
class InMemoryReviewRepository implements ReviewRepository {
  final Map<String, Set<String>> _verifiers = {};
  final List<RouteSuggestion> _suggestions = [];
  int _nextId = 1;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Set<String> _verifiersOf(String routeId) =>
      Set<String>.of(_verifiers[routeId] ?? <String>{});

  List<RouteSuggestion> _suggestionsFor(String routeId, String ownerId) {
    final list = _suggestions
        .where((s) => s.routeId == routeId && s.routeOwnerId == ownerId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Stream<Set<String>> watchVerifiers(String routeId) async* {
    yield _verifiersOf(routeId);
    await for (final _ in _changes.stream) {
      yield _verifiersOf(routeId);
    }
  }

  @override
  Future<void> verify({required String routeId, required String uid}) async {
    _verifiers.putIfAbsent(routeId, () => <String>{}).add(uid);
    _changes.add(null);
  }

  @override
  Future<void> unverify({required String routeId, required String uid}) async {
    _verifiers[routeId]?.remove(uid);
    _changes.add(null);
  }

  @override
  Future<void> submitSuggestion(RouteSuggestion suggestion) async {
    _suggestions.add(suggestion.copyWith(id: 'suggestion-${_nextId++}'));
    _changes.add(null);
  }

  @override
  Stream<List<RouteSuggestion>> watchSuggestions({
    required String routeId,
    required String ownerId,
  }) async* {
    yield _suggestionsFor(routeId, ownerId);
    await for (final _ in _changes.stream) {
      yield _suggestionsFor(routeId, ownerId);
    }
  }

  List<RouteSuggestion> _forOwner(String ownerId) => _suggestions
      .where((s) => s.routeOwnerId == ownerId)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Stream<List<RouteSuggestion>> watchSuggestionsForOwner(
      String ownerId) async* {
    yield _forOwner(ownerId);
    await for (final _ in _changes.stream) {
      yield _forOwner(ownerId);
    }
  }

  @override
  Future<void> setSuggestionStatus(String id, String status) async {
    final i = _suggestions.indexWhere((s) => s.id == id);
    if (i != -1) {
      _suggestions[i] = _suggestions[i].copyWith(status: status);
      _changes.add(null);
    }
  }

  @override
  Future<List<RouteSuggestion>> suggestionsBy(String uid) async =>
      _suggestions.where((s) => s.authorId == uid).toList();

  @override
  Future<Set<String>> verifiedRouteIdsBy(String uid) async => {
        for (final entry in _verifiers.entries)
          if (entry.value.contains(uid)) entry.key,
      };

  @override
  Future<void> deleteAllBy(String uid) async {
    for (final set in _verifiers.values) {
      set.remove(uid);
    }
    _suggestions
        .removeWhere((s) => s.authorId == uid || s.routeOwnerId == uid);
    _changes.add(null);
  }
}
