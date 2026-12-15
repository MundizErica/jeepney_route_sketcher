import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/core/errors/app_exceptions.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_filter_view_model.dart';
import 'package:jeepney_route_sketcher/features/saved/model/saved_repository.dart';
import 'package:jeepney_route_sketcher/features/saved/view_model/saved_actions_view_model.dart';
import 'package:jeepney_route_sketcher/features/saved/view_model/saved_providers.dart';
import 'package:latlong2/latlong.dart';

/// A repository that always fails, to test error handling.
class _FailingSavedRepository implements SavedRepository {
  @override
  Stream<Set<String>> watchSavedIds(String uid) => Stream.value(<String>{});
  @override
  Future<void> save(String uid, String routeId) =>
      throw const RouteRepositoryException('Cannot reach the server.');
  @override
  Future<void> unsave(String uid, String routeId) =>
      throw const RouteRepositoryException('Cannot reach the server.');
  @override
  Future<void> deleteAll(String uid) =>
      throw const RouteRepositoryException('Cannot reach the server.');
}

void main() {
  const erica = AppUser(uid: 'u1', email: 'erica@example.com', displayName: 'Erica');

  ProviderContainer makeContainer(SavedRepository repo, {bool loggedIn = true}) {
    final c = ProviderContainer(
      overrides: [
        savedRepositoryProvider.overrideWithValue(repo),
        authRepositoryProvider.overrideWithValue(
          InMemoryAuthRepository(signedIn: loggedIn ? erica : null),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// Waits until the saved ids provider has a value.
  Future<Set<String>> savedIds(ProviderContainer c) async {
    // Keep the provider alive and let the auth + saved streams deliver.
    final sub = c.listen(savedIdsProvider, (_, __) {});
    addTearDown(sub.close);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return c.read(savedIdsProvider).valueOrNull ?? <String>{};
  }

  group('saving a route', () {
    test('toggle saves a route, then removes it', () async {
      final c = makeContainer(InMemorySavedRepository());
      await savedIds(c);
      final actions = c.read(savedActionsProvider.notifier);

      expect(await actions.toggle('r1'), isNull);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(await savedIds(c), {'r1'});

      expect(await actions.toggle('r1'), isNull);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(await savedIds(c), isEmpty);
    });

    test('asks the user to log in when nobody is logged in', () async {
      final c = makeContainer(InMemorySavedRepository(), loggedIn: false);
      final message = await c.read(savedActionsProvider.notifier).toggle('r1');
      expect(message, 'Please log in to save routes.');
    });

    test('returns the repository error message when saving fails', () async {
      final c = makeContainer(_FailingSavedRepository());
      await savedIds(c);
      final message = await c.read(savedActionsProvider.notifier).toggle('r1');
      expect(message, 'Cannot reach the server.');
      // The button is free to use again.
      expect(c.read(savedActionsProvider), isFalse);
    });

    test('each user only sees their own saved routes', () async {
      final repo = InMemorySavedRepository();
      await repo.save('u1', 'r1');
      await repo.save('u2', 'r2');
      expect(await repo.watchSavedIds('u1').first, {'r1'});
      expect(await repo.watchSavedIds('u2').first, {'r2'});
    });
  });

  group('applyRouteFilter', () {
    RouteModel route(String id, String authorId) => RouteModel(
          id: id,
          name: 'Route $id',
          authorId: authorId,
          path: [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)],
          createdAt: DateTime(2026, 12, 4),
        );

    final routes = [route('a', 'u1'), route('b', 'u2'), route('c', 'u1')];

    test('All shows every route', () {
      final shown = applyRouteFilter(routes, RouteFilter.all,
          userId: 'u1', savedIds: {});
      expect(shown.map((r) => r.id), ['a', 'b', 'c']);
    });

    test('My routes shows only the routes of this user', () {
      final shown = applyRouteFilter(routes, RouteFilter.mine,
          userId: 'u1', savedIds: {});
      expect(shown.map((r) => r.id), ['a', 'c']);
    });

    test('My routes is empty when logged out', () {
      final shown = applyRouteFilter(routes, RouteFilter.mine,
          userId: null, savedIds: {});
      expect(shown, isEmpty);
    });

    test('Saved shows only saved routes, and ignores deleted ones', () {
      final shown = applyRouteFilter(routes, RouteFilter.saved,
          userId: 'u1', savedIds: {'b', 'gone'});
      expect(shown.map((r) => r.id), ['b']);
    });
  });
}
