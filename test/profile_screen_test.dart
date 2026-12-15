import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/consent/model/consent_repository.dart';
import 'package:jeepney_route_sketcher/features/consent/view_model/consent_providers.dart';
import 'package:jeepney_route_sketcher/features/profile/view/delete_account_screen.dart';
import 'package:jeepney_route_sketcher/features/profile/view/profile_screen.dart';
import 'package:jeepney_route_sketcher/features/review/model/review_repository.dart';
import 'package:jeepney_route_sketcher/features/review/view_model/review_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:jeepney_route_sketcher/features/saved/model/saved_repository.dart';
import 'package:jeepney_route_sketcher/features/saved/view_model/saved_providers.dart';

const _erica = AppUser(
  uid: 'u1',
  email: 'erica@example.com',
  displayName: 'Erica Mae',
);

Widget _app(Widget screen) => ProviderScope(
      overrides: [
        authRepositoryProvider
            .overrideWithValue(InMemoryAuthRepository(signedIn: _erica)),
        routeRepositoryProvider.overrideWithValue(InMemoryRouteRepository()),
        savedRepositoryProvider.overrideWithValue(InMemorySavedRepository()),
        reviewRepositoryProvider.overrideWithValue(InMemoryReviewRepository()),
        consentRepositoryProvider.overrideWithValue(InMemoryConsentRepository()),
      ],
      child: MaterialApp(home: screen),
    );

/// The default test window is small, and a ListView only builds the items it
/// can see. A tall window makes sure every item is built.
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('the profile shows the name, the email and the account pages',
      (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(const ProfileScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Erica Mae'), findsOneWidget);
    expect(find.text('erica@example.com'), findsOneWidget);
    expect(find.text('Routes added'), findsOneWidget);
    expect(find.text('Saved routes'), findsWidgets);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Privacy and your data'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('the delete page asks for the password before deleting',
      (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(const DeleteAccountScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Your password'), findsOneWidget);
    expect(find.text('What will be deleted'), findsOneWidget);

    // Tapping Delete with no password shows a message and deletes nothing.
    await tester.tap(find.byIcon(Icons.delete_forever));
    await tester.pumpAndSettle();
    expect(find.text('Enter your password.'), findsOneWidget);
  });
}
