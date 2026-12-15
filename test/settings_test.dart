import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/settings/view/settings_screen.dart';

const _erica = AppUser(uid: 'u1', email: 'erica@example.com', displayName: 'Erica');

void main() {
  late InMemoryAuthRepository auth;

  Widget app() => ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(auth)],
        child: const MaterialApp(home: SettingsScreen()),
      );

  setUp(() => auth = InMemoryAuthRepository(signedIn: _erica));

  testWidgets('settings lists the account pages and the app version',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Privacy and your data'), findsOneWidget);
    expect(find.text('About Jeepney Route Sketcher'), findsOneWidget);
    expect(find.text('App version $appVersion'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('About opens a box with the tagline', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('About Jeepney Route Sketcher'));
    await tester.pumpAndSettle();

    expect(find.text('Draw it. Share it. Ride it.'), findsOneWidget);
  });

  testWidgets('Log out logs the user out', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(auth.currentUser, isNull);
  });
}
