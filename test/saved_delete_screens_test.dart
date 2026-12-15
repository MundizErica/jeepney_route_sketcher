import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/consent/model/consent_repository.dart';
import 'package:jeepney_route_sketcher/features/consent/view_model/consent_providers.dart';
import 'package:jeepney_route_sketcher/features/profile/view/delete_account_screen.dart';
import 'package:jeepney_route_sketcher/features/profile/view/privacy_data_screen.dart';
import 'package:jeepney_route_sketcher/features/review/model/review_repository.dart';
import 'package:jeepney_route_sketcher/features/review/view_model/review_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:jeepney_route_sketcher/features/saved/model/saved_repository.dart';
import 'package:jeepney_route_sketcher/features/saved/view/saved_routes_screen.dart';
import 'package:jeepney_route_sketcher/features/saved/view_model/saved_providers.dart';
import 'package:latlong2/latlong.dart';

const _erica = AppUser(uid: 'u1', email: 'erica@example.com', displayName: 'Erica');

void main() {
  late InMemoryAuthRepository auth;
  late InMemoryRouteRepository routes;
  late InMemorySavedRepository saved;

  List<Override> overrides() => [
        authRepositoryProvider.overrideWithValue(auth),
        routeRepositoryProvider.overrideWithValue(routes),
        savedRepositoryProvider.overrideWithValue(saved),
        reviewRepositoryProvider.overrideWithValue(InMemoryReviewRepository()),
        consentRepositoryProvider.overrideWithValue(InMemoryConsentRepository()),
      ];

  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Future<RouteModel> addRoute(String name) => routes.create(RouteModel(
        id: '',
        name: name,
        authorId: 'sam',
        authorName: 'Sam',
        path: [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)],
        createdAt: DateTime(2026, 12, 1),
      ));

  setUp(() {
    auth = InMemoryAuthRepository(signedIn: _erica);
    routes = InMemoryRouteRepository();
    saved = InMemorySavedRepository();
  });

  group('Saved routes screen', () {
    Widget app() => ProviderScope(
          overrides: overrides(),
          child: const MaterialApp(home: SavedRoutesScreen()),
        );

    testWidgets('shows a message when nothing is saved', (tester) async {
      useTallScreen(tester);
      await addRoute('Cubao - Quiapo');
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.text('No saved routes yet'), findsOneWidget);
      expect(find.text('Cubao - Quiapo'), findsNothing);
    });

    testWidgets('lists only the routes this user saved', (tester) async {
      useTallScreen(tester);
      final one = await addRoute('Cubao - Quiapo');
      await addRoute('Matina - Bankerohan');
      await saved.save('u1', one.id);

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.text('Cubao - Quiapo'), findsOneWidget);
      expect(find.text('Matina - Bankerohan'), findsNothing);
    });
  });

  group('Delete account screen', () {
    Widget app() => ProviderScope(
          overrides: overrides(),
          child: const MaterialApp(home: DeleteAccountScreen()),
        );

    testWidgets('lists what is deleted and needs a password', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.text('What will be deleted'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.delete_forever));
      await tester.pumpAndSettle();

      expect(find.text('Enter your password.'), findsOneWidget);
      expect(auth.currentUser, isNotNull);
    });

    testWidgets('deletes the account and the data after the password',
        (tester) async {
      useTallScreen(tester);
      final mine = await routes.create(RouteModel(
        id: '',
        name: 'Erica route',
        authorId: 'u1',
        authorName: 'Erica',
        path: [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)],
        createdAt: DateTime(2026, 12, 1),
      ));
      await saved.save('u1', mine.id);

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'secret123');
      await tester.tap(find.byIcon(Icons.delete_forever));
      await tester.pumpAndSettle();

      expect(auth.currentUser, isNull);
      expect(await routes.watchAll().first, isEmpty);
      expect(await saved.watchSavedIds('u1').first, isEmpty);
    });
  });

  testWidgets('the privacy page opens the delete account page', (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: overrides(),
      child: MaterialApp.router(
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, __) => const PrivacyDataScreen()),
            GoRoute(
              path: '/delete-account',
              builder: (_, __) => const Scaffold(body: Text('DELETE PAGE')),
            ),
          ],
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete my account and data'));
    await tester.pumpAndSettle();

    expect(find.text('DELETE PAGE'), findsOneWidget);
  });
}
