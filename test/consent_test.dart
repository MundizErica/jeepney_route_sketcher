import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/consent/model/consent_record.dart';
import 'package:jeepney_route_sketcher/features/consent/model/consent_repository.dart';
import 'package:jeepney_route_sketcher/features/consent/view/consent_screen.dart';
import 'package:jeepney_route_sketcher/features/consent/view_model/consent_providers.dart';
import 'package:jeepney_route_sketcher/features/consent/view_model/consent_view_model.dart';
import 'package:jeepney_route_sketcher/features/profile/view/privacy_data_screen.dart';
import 'package:jeepney_route_sketcher/features/review/model/review_repository.dart';
import 'package:jeepney_route_sketcher/features/review/view_model/review_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:jeepney_route_sketcher/features/saved/model/saved_repository.dart';
import 'package:jeepney_route_sketcher/features/saved/view_model/saved_providers.dart';

const _erica = AppUser(uid: 'u1', email: 'erica@example.com', displayName: 'Erica');

void main() {
  late InMemoryConsentRepository consent;
  late InMemoryAuthRepository auth;

  List<Override> overrides() => [
        authRepositoryProvider.overrideWithValue(auth),
        consentRepositoryProvider.overrideWithValue(consent),
        routeRepositoryProvider.overrideWithValue(InMemoryRouteRepository()),
        savedRepositoryProvider.overrideWithValue(InMemorySavedRepository()),
        reviewRepositoryProvider.overrideWithValue(InMemoryReviewRepository()),
      ];

  setUp(() {
    consent = InMemoryConsentRepository();
    auth = InMemoryAuthRepository(signedIn: _erica);
  });

  group('consentRedirect (where the router sends a logged-in user)', () {
    final current = ConsentRecord(
      version: privacyNoticeVersion,
      acceptedAt: DateTime(2026, 12, 6),
    );
    final old = ConsentRecord(version: '0.1', acceptedAt: DateTime(2026, 1, 1));

    test('no consent sends the user to the consent screen', () {
      expect(
        consentRedirect(isLoading: false, record: null, path: '/home'),
        '/consent',
      );
    });

    test('consent for an older notice asks again', () {
      expect(
        consentRedirect(isLoading: false, record: old, path: '/routes'),
        '/consent',
      );
    });

    test('the consent screen itself is not redirected', () {
      expect(
        consentRedirect(isLoading: false, record: null, path: '/consent'),
        isNull,
      );
    });

    test('with consent the user stays, and leaves the consent screen', () {
      expect(
        consentRedirect(isLoading: false, record: current, path: '/home'),
        isNull,
      );
      expect(
        consentRedirect(isLoading: false, record: current, path: '/consent'),
        '/home',
      );
    });

    test('nothing happens while the record is loading', () {
      expect(
        consentRedirect(isLoading: true, record: null, path: '/home'),
        isNull,
      );
    });
  });

  group('ConsentViewModel', () {
    test('accept saves the record for this user and this notice version',
        () async {
      final c = ProviderContainer(overrides: overrides());
      addTearDown(c.dispose);

      expect(await c.read(consentViewModelProvider.notifier).accept(), isTrue);

      final record = await consent.watchConsent('u1').first;
      expect(record, isNotNull);
      expect(record!.version, privacyNoticeVersion);
    });

    test('accept asks the user to log in when nobody is logged in', () async {
      auth = InMemoryAuthRepository();
      final c = ProviderContainer(overrides: overrides());
      addTearDown(c.dispose);

      expect(await c.read(consentViewModelProvider.notifier).accept(), isFalse);
      expect(c.read(consentViewModelProvider).error, 'Please log in again.');
    });

    test('delete removes the record', () async {
      await consent.accept('u1', privacyNoticeVersion);
      await consent.delete('u1');
      expect(await consent.watchConsent('u1').first, isNull);
    });
  });

  group('consent screen', () {
    void useTallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    Widget app(Widget screen) => ProviderScope(
          overrides: overrides(),
          child: MaterialApp(home: screen),
        );

    bool agreeEnabled(WidgetTester tester) => tester
        .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Agree and continue'))
        .onPressed != null;

    testWidgets('Agree stays off until the box is ticked, then saves',
        (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(const ConsentScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Your privacy matters'), findsOneWidget);
      expect(find.text('What we keep'), findsOneWidget);
      expect(agreeEnabled(tester), isFalse);

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(agreeEnabled(tester), isTrue);

      await tester.tap(find.text('Agree and continue'));
      await tester.pumpAndSettle();

      final record = await consent.watchConsent('u1').first;
      expect(record?.version, privacyNoticeVersion);
    });

    testWidgets('Decline logs the user out', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(const ConsentScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Decline and log out'));
      await tester.pumpAndSettle();

      expect(auth.currentUser, isNull);
      expect(await consent.watchConsent('u1').first, isNull);
    });

    testWidgets('the privacy page shows when the user agreed', (tester) async {
      useTallScreen(tester);
      await consent.accept('u1', privacyNoticeVersion);
      await tester.pumpWidget(app(const PrivacyDataScreen()));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('You agreed to privacy notice $privacyNoticeVersion'),
        findsOneWidget,
      );
    });
  });
}
