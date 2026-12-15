import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:jeepney_route_sketcher/features/saved/model/saved_repository.dart';
import 'package:jeepney_route_sketcher/features/saved/view_model/saved_providers.dart';
import 'package:jeepney_route_sketcher/features/search/view/search_results_screen.dart';
import 'package:jeepney_route_sketcher/features/search/view/search_screen.dart';
import 'package:jeepney_route_sketcher/features/search/view_model/search_view_model.dart';
import 'package:latlong2/latlong.dart';

RouteModel _route(
  String name, {
  double fare = 13,
  double endLat = 14.61,
  DateTime? createdAt,
}) {
  return RouteModel(
    id: name,
    name: name,
    fare: fare,
    path: [const LatLng(14.60, 121.00), LatLng(endLat, 121.00)],
    createdAt: createdAt ?? DateTime.utc(2026, 12, 1),
  );
}

void main() {
  group('matchScore and searchRoutes', () {
    final forward = _route('Cubao - Quiapo', createdAt: DateTime.utc(2026, 12, 1));
    final reverse = _route('Quiapo - Cubao', createdAt: DateTime.utc(2026, 12, 5));
    final other = _route('Cubao - Divisoria');

    test('a route that runs From to To scores higher than one in reverse', () {
      final f = matchScore(forward, from: 'cubao', to: 'quiapo');
      final r = matchScore(reverse, from: 'cubao', to: 'quiapo');
      expect(f, greaterThan(r));
      expect(r, greaterThan(0));
    });

    test('best match puts the right direction first, even if it is older', () {
      final results = searchRoutes(
        [reverse, forward, other],
        const SearchFilter(from: 'cubao', to: 'quiapo'),
      );
      expect(results.map((r) => r.name), ['Cubao - Quiapo', 'Quiapo - Cubao']);
    });

    test('with no text, every route is kept', () {
      final results = searchRoutes([forward, reverse, other], const SearchFilter());
      expect(results, hasLength(3));
    });

    test('cheapest puts the lowest fare first', () {
      final results = searchRoutes(
        [_route('A', fare: 20), _route('B', fare: 10), _route('C', fare: 15)],
        const SearchFilter(sort: SearchSort.cheapest),
      );
      expect(results.map((r) => r.name), ['B', 'C', 'A']);
    });

    test('shortest puts the shortest distance first', () {
      final results = searchRoutes(
        [_route('Long', endLat: 14.70), _route('Short', endLat: 14.61)],
        const SearchFilter(sort: SearchSort.shortest),
      );
      expect(results.map((r) => r.name), ['Short', 'Long']);
    });

    test('newest puts the latest route first', () {
      final results = searchRoutes(
        [forward, reverse],
        const SearchFilter(sort: SearchSort.newest),
      );
      expect(results.first.name, 'Quiapo - Cubao');
    });
  });

  group('partialMatches', () {
    final routes = [
      _route('Cubao - Divisoria'),
      _route('Colon - Quiapo'),
      _route('Davao - Toril'),
    ];

    test('lists routes that match only one of the two places', () {
      final partial = partialMatches(
        routes,
        const SearchFilter(from: 'cubao', to: 'quiapo'),
      );
      expect(partial.map((r) => r.name), ['Cubao - Divisoria', 'Colon - Quiapo']);
    });

    test('is empty when only one place was typed', () {
      expect(partialMatches(routes, const SearchFilter(from: 'cubao')), isEmpty);
    });
  });

  group('SearchViewModel', () {
    test('swap exchanges From and To and keeps the rest', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final vm = c.read(searchProvider.notifier);
      vm.setFrom('cubao');
      vm.setTo('quiapo');
      vm.setVehicleType('Modern');
      vm.setSort(SearchSort.cheapest);
      vm.swap();

      final filter = c.read(searchProvider);
      expect(filter.from, 'quiapo');
      expect(filter.to, 'cubao');
      expect(filter.vehicleType, 'Modern');
      expect(filter.sort, SearchSort.cheapest);
    });
  });

  group('screens', () {
    void useTallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    Future<ProviderContainer> pumpResults(
      WidgetTester tester,
      List<RouteModel> routes,
      SearchFilter filter,
    ) async {
      useTallScreen(tester);
      final repo = InMemoryRouteRepository();
      for (final r in routes) {
        await repo.create(r);
      }
      final container = ProviderContainer(
        overrides: [
          routeRepositoryProvider.overrideWithValue(repo),
          authRepositoryProvider.overrideWithValue(InMemoryAuthRepository()),
          savedRepositoryProvider.overrideWithValue(InMemorySavedRepository()),
        ],
      );
      addTearDown(container.dispose);
      final vm = container.read(searchProvider.notifier);
      vm.setFrom(filter.from);
      vm.setTo(filter.to);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: SearchResultsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('the results show the matching routes and the sort chips',
        (tester) async {
      await pumpResults(
        tester,
        [_route('Cubao - Quiapo'), _route('Davao - Toril')],
        const SearchFilter(from: 'cubao', to: 'quiapo'),
      );
      expect(find.text('cubao → quiapo'), findsOneWidget);
      expect(find.text('1 route found'), findsOneWidget);
      expect(find.text('Cubao - Quiapo'), findsOneWidget);
      expect(find.text('Davao - Toril'), findsNothing);
      expect(find.text('Best match'), findsOneWidget);
      expect(find.text('Cheapest'), findsOneWidget);
    });

    testWidgets('no match shows a message and the one-place suggestions',
        (tester) async {
      await pumpResults(
        tester,
        [_route('Cubao - Divisoria'), _route('Davao - Toril')],
        const SearchFilter(from: 'cubao', to: 'quiapo'),
      );
      expect(find.text('No routes found'), findsOneWidget);
      expect(find.text('These routes match one of your places'), findsOneWidget);
      expect(find.text('Cubao - Divisoria'), findsOneWidget);
      expect(find.text('Davao - Toril'), findsNothing);
    });

    testWidgets('the search screen has From, To and a Search button',
        (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: SearchScreen())),
      );
      await tester.pumpAndSettle();
      expect(find.text('From (place or area)'), findsOneWidget);
      expect(find.text('To (place or area)'), findsOneWidget);
      expect(find.text('Search routes'), findsOneWidget);
    });
  });
}
