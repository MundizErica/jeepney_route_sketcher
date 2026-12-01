import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view/routes_screen.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:latlong2/latlong.dart';

Widget _app(RouteRepository repo) => ProviderScope(
      overrides: [routeRepositoryProvider.overrideWithValue(repo)],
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
        path: [LatLng(14.6195, 121.0529), LatLng(14.5995, 120.9842)],
        createdAt: DateTime.now(),
      ),
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    expect(find.text('Cubao - Quiapo'), findsOneWidget);
    expect(find.text('No routes yet'), findsNothing);
  });
}
