import 'dart:async';

import '../../../core/errors/app_exceptions.dart';
import 'route_model.dart';

/// The only place that knows where routes are stored.
/// ViewModels talk to this interface, never to Firebase directly.
///
/// The four CRUD operations:
///   Create -> [create]     Read -> [watchAll]
///   Update -> [update]     Delete -> [delete]
abstract class RouteRepository {
  /// Saves a new route and returns it with its new id.
  Future<RouteModel> create(RouteModel route);

  /// A live list of all routes, newest first. It updates by itself
  /// whenever a route is created, changed or deleted.
  Stream<List<RouteModel>> watchAll();

  /// Saves changes to an existing route.
  Future<void> update(RouteModel route);

  /// Removes a route.
  Future<void> delete(String id);
}

/// Storage in memory. Used by the unit tests, and as a fallback when
/// Firebase is not set up yet. It stores the same map shape as Firestore.
class InMemoryRouteRepository implements RouteRepository {
  final Map<String, Map<String, Object?>> _docs = {};
  final StreamController<List<RouteModel>> _changes =
      StreamController<List<RouteModel>>.broadcast();

  List<RouteModel> _snapshot() {
    final list =
        _docs.entries.map((e) => RouteModel.fromMap(e.key, e.value)).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void _notify() => _changes.add(_snapshot());

  @override
  Future<RouteModel> create(RouteModel route) async {
    final saved =
        route.copyWith(id: DateTime.now().microsecondsSinceEpoch.toString());
    _docs[saved.id] = saved.toMap();
    _notify();
    return saved;
  }

  @override
  Stream<List<RouteModel>> watchAll() async* {
    yield _snapshot();
    yield* _changes.stream;
  }

  @override
  Future<void> update(RouteModel route) async {
    if (!_docs.containsKey(route.id)) {
      throw const RouteRepositoryException(
          'This route no longer exists. It may have been deleted.');
    }
    _docs[route.id] = route.toMap();
    _notify();
  }

  @override
  Future<void> delete(String id) async {
    _docs.remove(id);
    _notify();
  }
}
