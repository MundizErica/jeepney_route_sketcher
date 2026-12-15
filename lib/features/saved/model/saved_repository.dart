import 'dart:async';

/// The only place that knows how saved routes are stored.
/// A saved route is just the id of a route that one user saved.
abstract class SavedRepository {
  /// The ids of the routes this user saved. Sends a new set on every change.
  Stream<Set<String>> watchSavedIds(String uid);

  Future<void> save(String uid, String routeId);

  Future<void> unsave(String uid, String routeId);

  /// Removes everything this user saved (used when deleting an account).
  Future<void> deleteAll(String uid);
}

/// Saved routes kept in memory. Used by unit tests, and as a fallback when
/// Firebase is not set up. Everything is lost when the app restarts.
class InMemorySavedRepository implements SavedRepository {
  final Map<String, Set<String>> _saved = {};
  final StreamController<String> _changes = StreamController<String>.broadcast();

  Set<String> _idsOf(String uid) => Set<String>.of(_saved[uid] ?? <String>{});

  @override
  Stream<Set<String>> watchSavedIds(String uid) async* {
    yield _idsOf(uid);
    await for (final changedUid in _changes.stream) {
      if (changedUid == uid) yield _idsOf(uid);
    }
  }

  @override
  Future<void> save(String uid, String routeId) async {
    _saved.putIfAbsent(uid, () => <String>{}).add(routeId);
    _changes.add(uid);
  }

  @override
  Future<void> unsave(String uid, String routeId) async {
    _saved[uid]?.remove(routeId);
    _changes.add(uid);
  }

  @override
  Future<void> deleteAll(String uid) async {
    _saved.remove(uid);
    _changes.add(uid);
  }
}
