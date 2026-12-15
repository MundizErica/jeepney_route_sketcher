import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view/routes_screen.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:jeepney_route_sketcher/features/saved/model/saved_repository.dart';
import 'package:jeepney_route_sketcher/features/saved/view_model/saved_providers.dart';
import 'package:latlong2/latlong.dart';

Widget _app(RouteRepository repo) => ProviderScope(
      overrides: [
        routeRepositoryProvider.overrideWithValue(repo),
        authRepositoryProvider.overrideWithValue(InMemoryAuthRepository()),
        savedRepositoryProvider.overrideWithValue(InMemorySavedRepository()),
      ],
      child: const MaterialApp(home: RoutesScreen()),
    );

void main() {
  testWidgets('shows the empty message when there are no routes',
      (tester) async {
    await tester.pumpWidget(_app(InMemoryRouteRepository()));
    await tester.pumpAndSettle();
    expect(find.text('No routes yet'), findsOneWidget);
  });

  testWidgets('shows saved routes', (tester) async {
    final repo = InMemoryRouteRepository();
    await repo.create(
      RouteModel(
        id: '',
        name: 'Cubao - Quiapo',
        path: [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)],
        createdAt: DateTime.now(),
      ),
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    expect(find.text('Cubao - Quiapo'), findsOneWidget);
    expect(find.text('No routes yet'), findsNothing);
  });

  testWidgets('has the All, My routes and Saved chips', (tester) async {
    await tester.pumpWidget(_app(InMemoryRouteRepository()));
    await tester.pumpAndSettle();
    expect(find.text('All'), findsOneWidget);
    expect(find.text('My routes'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('the Saved chip shows a friendly message when nothing is saved',
      (tester) async {
    final repo = InMemoryRouteRepository();
    await repo.create(
      RouteModel(
        id: '',
        name: 'Cubao - Quiapo',
        path: [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)],
        createdAt: DateTime.now(),
      ),
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('No saved routes yet'), findsOneWidget);
    expect(find.text('Cubao - Quiapo'), findsNothing);
  });
}
