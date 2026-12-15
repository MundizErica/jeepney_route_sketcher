import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/core/errors/app_exceptions.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_actions_view_model.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:latlong2/latlong.dart';

/// A repository that always fails, to test error handling.
class _FailingRepository implements RouteRepository {
  @override
  Future<RouteModel> create(RouteModel route) =>
      throw const RouteRepositoryException('Cannot reach the server.');
  @override
  Stream<List<RouteModel>> watchAll() => const Stream.empty();
  @override
  Future<void> update(RouteModel route) =>
      throw const RouteRepositoryException('Cannot reach the server.');
  @override
  Future<void> delete(String id) =>
      throw const RouteRepositoryException('Cannot reach the server.');
  @override
  Future<void> deleteByAuthor(String authorId) =>
      throw const RouteRepositoryException('Cannot reach the server.');
  @override
  Future<void> renameAuthor(String authorId, String newName) =>
      throw const RouteRepositoryException('Cannot reach the server.');
}

void main() {
  final path = [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)];

  const erica = AppUser(uid: 'u1', email: 'erica@example.com', displayName: 'Erica');

  ProviderContainer makeContainer(RouteRepository repo, {bool loggedIn = true}) {
    final c = ProviderContainer(
      overrides: [
        routeRepositoryProvider.overrideWithValue(repo),
        authRepositoryProvider.overrideWithValue(
          InMemoryAuthRepository(signedIn: loggedIn ? erica : null),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<List<RouteModel>> all(RouteRepository repo) => repo.watchAll().first;

  group('with a working repository', () {
    late InMemoryRouteRepository repo;
    late ProviderContainer container;
    late RouteActionsViewModel actions;

    setUp(() {
      repo = InMemoryRouteRepository();
      container = makeContainer(repo);
      actions = container.read(routeActionsProvider.notifier);
    });

    Future<bool> createValid() => actions.create(
          name: '  Cubao - Quiapo ',
          code: 'R-014',
          vehicleType: 'Modern',
          area: 'Metro Manila',
          fareText: '15',
          path: path,
        );

    test('CREATE saves a trimmed route', () async {
      expect(await createValid(), isTrue);
      final routes = await all(repo);
      expect(routes, hasLength(1));
      expect(routes.first.name, 'Cubao - Quiapo');
      expect(routes.first.fare, 15);
      expect(routes.first.path, hasLength(2));
      expect(container.read(routeActionsProvider).error, isNull);
    });

    test('CREATE saves who added the route', () async {
      await createValid();
      final saved = (await all(repo)).first;
      expect(saved.authorId, 'u1');
      expect(saved.authorName, 'Erica');
    });

    test('CREATE with invalid input fails and saves nothing', () async {
      final ok = await actions.create(
        name: '',
        code: '',
        vehicleType: 'Modern',
        area: 'Metro Manila',
        fareText: '15',
        path: path,
      );
      expect(ok, isFalse);
      expect(container.read(routeActionsProvider).error, 'Enter a route name.');
      expect(await all(repo), isEmpty);
    });

    test('CREATE with fewer than 2 points fails', () async {
      final ok = await actions.create(
        name: 'Test route',
        code: '',
        vehicleType: 'Modern',
        area: 'Metro Manila',
        fareText: '15',
        path: [const LatLng(14.6, 121.0)],
      );
      expect(ok, isFalse);
      expect(await all(repo), isEmpty);
    });

    test('UPDATE changes the route and keeps its path', () async {
      await createValid();
      final saved = (await all(repo)).first;

      final ok = await actions.update(
        saved,
        name: 'Cubao - Divisoria',
        code: '',
        vehicleType: 'Traditional',
        area: 'Metro Manila',
        fareText: '20',
      );

      expect(ok, isTrue);
      final updated = (await all(repo)).first;
      expect(updated.id, saved.id);
      expect(updated.name, 'Cubao - Divisoria');
      expect(updated.fare, 20);
      expect(updated.path, hasLength(2));
    });

    test('UPDATE with a bad fare fails and keeps the old data', () async {
      await createValid();
      final saved = (await all(repo)).first;

      final ok = await actions.update(
        saved,
        name: 'Cubao - Quiapo',
        code: '',
        vehicleType: 'Modern',
        area: 'Metro Manila',
        fareText: 'abc',
      );

      expect(ok, isFalse);
      expect((await all(repo)).first.fare, 15);
    });

    test('UPDATE of a deleted route reports a clear error', () async {
      await createValid();
      final saved = (await all(repo)).first;
      await repo.delete(saved.id);

      final ok = await actions.update(
        saved,
        name: 'Cubao - Quiapo',
        code: '',
        vehicleType: 'Modern',
        area: 'Metro Manila',
        fareText: '15',
      );

      expect(ok, isFalse);
      expect(container.read(routeActionsProvider).error,
          contains('no longer exists'));
    });

    test('DELETE removes the route', () async {
      await createValid();
      final saved = (await all(repo)).first;

      expect(await actions.delete(saved.id), isTrue);
      expect(await all(repo), isEmpty);
    });

    test('READ stream sends a new list after every change', () async {
      final lengths = <int>[];
      final sub = repo.watchAll().listen((list) => lengths.add(list.length));
      await Future<void>.delayed(Duration.zero);
      await createValid();
      await Future<void>.delayed(Duration.zero);
      final saved = (await all(repo)).first;
      await actions.delete(saved.id);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(lengths, [0, 1, 0]);
    });
  });

  group('without a login', () {
    test('CREATE is refused and nothing is saved', () async {
      final repo = InMemoryRouteRepository();
      final container = makeContainer(repo, loggedIn: false);
      final ok = await container.read(routeActionsProvider.notifier).create(
            name: 'Test route',
            code: '',
            vehicleType: 'Modern',
            area: 'Metro Manila',
            fareText: '15',
            path: path,
          );
      expect(ok, isFalse);
      expect(container.read(routeActionsProvider).error,
          'Please log in to add a route.');
      expect(await all(repo), isEmpty);
    });
  });

  group('with a failing repository', () {
    test('every action returns false and shows the error message', () async {
      final container = makeContainer(_FailingRepository());
      final actions = container.read(routeActionsProvider.notifier);

      final created = await actions.create(
        name: 'Test route',
        code: '',
        vehicleType: 'Modern',
        area: 'Metro Manila',
        fareText: '15',
        path: path,
      );
      expect(created, isFalse);
      expect(container.read(routeActionsProvider).error,
          'Cannot reach the server.');
      expect(container.read(routeActionsProvider).isBusy, isFalse);

      expect(await actions.delete('x'), isFalse);
    });
  });
}
