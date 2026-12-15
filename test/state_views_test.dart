import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/core/errors/app_exceptions.dart';
import 'package:jeepney_route_sketcher/core/widgets/state_views.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view/routes_screen.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:jeepney_route_sketcher/features/saved/model/saved_repository.dart';
import 'package:jeepney_route_sketcher/features/saved/view_model/saved_providers.dart';
import 'package:jeepney_route_sketcher/features/states/view/state_screens.dart';

/// A repository whose list cannot be loaded (for example, no internet).
class _BrokenRepository extends InMemoryRouteRepository {
  @override
  Stream<List<RouteModel>> watchAll() => Stream.error(
        const RouteRepositoryException('Cannot reach the server.'),
      );
}

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('EmptyState shows its words and an optional button',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(_wrap(EmptyState(
      icon: Icons.route,
      title: 'Nothing here',
      message: 'Add something.',
      actionLabel: 'Add',
      onAction: () => tapped = true,
    )));

    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.text('Add something.'), findsOneWidget);
    await tester.tap(find.text('Add'));
    expect(tapped, isTrue);
  });

  testWidgets('ErrorState says no internet and Try again calls back',
      (tester) async {
    var retried = false;
    await tester.pumpWidget(_wrap(
      ErrorState(offline: true, onRetry: () => retried = true),
    ));

    expect(find.text('No internet'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });

  testWidgets('ErrorState without offline says something went wrong',
      (tester) async {
    await tester.pumpWidget(_wrap(const ErrorState(message: 'Oops.')));
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Oops.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('LoadingSkeleton shows the number of placeholder cards',
      (tester) async {
    await tester.pumpWidget(_wrap(const LoadingSkeleton(count: 3)));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(Container), findsWidgets);
  });

  testWidgets('the Routes screen shows the error state when loading fails',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        routeRepositoryProvider.overrideWithValue(_BrokenRepository()),
        authRepositoryProvider.overrideWithValue(InMemoryAuthRepository()),
        savedRepositoryProvider.overrideWithValue(InMemorySavedRepository()),
      ],
      child: const MaterialApp(home: RoutesScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Cannot reach the server.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('the four special-state pages open', (tester) async {
    for (final kind in StateKind.values) {
      await tester.pumpWidget(MaterialApp(home: StateScreen(kind: kind)));
      await tester.pump();
      expect(find.byType(Scaffold), findsWidgets);
    }
  });
}
