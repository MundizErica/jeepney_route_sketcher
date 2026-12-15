import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/review/model/review_repository.dart';
import 'package:jeepney_route_sketcher/features/review/view/verify_route_screen.dart';
import 'package:jeepney_route_sketcher/features/review/view_model/review_actions_view_model.dart';
import 'package:jeepney_route_sketcher/features/review/view_model/review_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:latlong2/latlong.dart';

const _erica = AppUser(uid: 'u1', email: 'erica@example.com', displayName: 'Erica');

/// A route added by Sam. Erica is the one verifying it.
final _samsRoute = RouteModel(
  id: 'r1',
  name: 'Cubao - Quiapo',
  authorId: 'sam',
  authorName: 'Sam',
  path: [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)],
  createdAt: DateTime(2026, 12, 1),
);

final _ericasRoute = _samsRoute.copyWith(authorId: 'u1', authorName: 'Erica');

void main() {
  late InMemoryReviewRepository repo;

  ProviderContainer makeContainer({bool loggedIn = true}) {
    final c = ProviderContainer(
      overrides: [
        reviewRepositoryProvider.overrideWithValue(repo),
        authRepositoryProvider.overrideWithValue(
          InMemoryAuthRepository(signedIn: loggedIn ? _erica : null),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() => repo = InMemoryReviewRepository());

  group('verify a route', () {
    test('verifies, then takes the verification back', () async {
      final actions = makeContainer().read(reviewActionsProvider.notifier);

      expect(await actions.toggleVerify(_samsRoute), isNull);
      expect(await repo.watchVerifiers('r1').first, {'u1'});

      expect(await actions.toggleVerify(_samsRoute), isNull);
      expect(await repo.watchVerifiers('r1').first, isEmpty);
    });

    test('the owner cannot verify their own route', () async {
      final actions = makeContainer().read(reviewActionsProvider.notifier);
      expect(
        await actions.toggleVerify(_ericasRoute),
        'You added this route, so you cannot verify it.',
      );
      expect(await repo.watchVerifiers('r1').first, isEmpty);
    });

    test('asks the user to log in', () async {
      final actions =
          makeContainer(loggedIn: false).read(reviewActionsProvider.notifier);
      expect(
        await actions.toggleVerify(_samsRoute),
        'Please log in to verify a route.',
      );
    });
  });

  group('suggest an edit', () {
    test('sends the note to the owner of the route', () async {
      final actions = makeContainer().read(reviewActionsProvider.notifier);

      expect(
        await actions.suggest(_samsRoute, 'wrong_fare', '  The fare is now 15.  '),
        isNull,
      );

      final forSam =
          await repo.watchSuggestions(routeId: 'r1', ownerId: 'sam').first;
      expect(forSam, hasLength(1));
      expect(forSam.single.message, 'The fare is now 15.');
      expect(forSam.single.authorId, 'u1');
      expect(forSam.single.typeLabel, 'Wrong fare');

      // Nobody else can see it through the owner filter.
      final forOther =
          await repo.watchSuggestions(routeId: 'r1', ownerId: 'u1').first;
      expect(forOther, isEmpty);
    });

    test('a note that is too short is rejected', () async {
      final actions = makeContainer().read(reviewActionsProvider.notifier);
      expect(
        await actions.suggest(_samsRoute, 'other', 'bad'),
        'Tell us what is wrong (at least 5 characters).',
      );
      expect(await repo.suggestionsBy('u1'), isEmpty);
    });

    test('a note that is too long is rejected', () async {
      final actions = makeContainer().read(reviewActionsProvider.notifier);
      expect(
        await actions.suggest(_samsRoute, 'other', 'x' * 301),
        'Use 300 characters or less.',
      );
    });

    test('an unknown type is rejected', () async {
      final actions = makeContainer().read(reviewActionsProvider.notifier);
      expect(
        await actions.suggest(_samsRoute, 'nonsense', 'This is wrong.'),
        'Pick what is wrong with the route.',
      );
    });

    test('the owner is told to use Edit route instead', () async {
      final actions = makeContainer().read(reviewActionsProvider.notifier);
      expect(
        await actions.suggest(_ericasRoute, 'wrong_fare', 'The fare is wrong.'),
        'This is your route. Use "Edit route" to change it.',
      );
    });
  });

  group('deleting a user\'s review data', () {
    test('deleteAllBy removes only that user\'s records', () async {
      await repo.verify(routeId: 'r1', uid: 'u1');
      await repo.verify(routeId: 'r1', uid: 'u2');
      await makeContainer().read(reviewActionsProvider.notifier)
          .suggest(_samsRoute, 'closed', 'This route stopped running.');

      await repo.deleteAllBy('u1');

      expect(await repo.watchVerifiers('r1').first, {'u2'});
      expect(await repo.suggestionsBy('u1'), isEmpty);
    });
  });

  group('verify screen', () {
    void useTallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    Widget app(RouteModel? route, {AppUser? user = _erica}) => ProviderScope(
          overrides: [
            reviewRepositoryProvider.overrideWithValue(repo),
            authRepositoryProvider
                .overrideWithValue(InMemoryAuthRepository(signedIn: user)),
          ],
          child: MaterialApp(home: VerifyRouteScreen(route: route)),
        );

    testWidgets('a rider sees the verify button and the suggestion form',
        (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(_samsRoute));
      await tester.pumpAndSettle();

      expect(find.text('Is this route still correct?'), findsOneWidget);
      expect(find.text('Not verified yet'), findsOneWidget);
      expect(find.text('Yes, it is still correct'), findsOneWidget);
      expect(find.text('Send suggestion'), findsOneWidget);
      expect(find.text('Wrong fare'), findsOneWidget);
    });

    testWidgets('tapping verify shows "Verified by 1 rider"', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(_samsRoute));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Yes, it is still correct'));
      await tester.pumpAndSettle();

      expect(find.text('Verified by 1 rider'), findsOneWidget);
      expect(find.text('You verified this. Tap to undo.'), findsOneWidget);
    });

    testWidgets('a short note shows a friendly error', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(_samsRoute));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Send suggestion'));
      await tester.pumpAndSettle();

      expect(
        find.text('Tell us what is wrong (at least 5 characters).'),
        findsOneWidget,
      );
    });

    testWidgets('the owner cannot verify or send a suggestion', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(_ericasRoute));
      await tester.pumpAndSettle();

      expect(find.text('Yes, it is still correct'), findsNothing);
      expect(find.text('Send suggestion'), findsNothing);
    });

    testWidgets('without a route it shows a friendly message', (tester) async {
      await tester.pumpWidget(app(null));
      await tester.pumpAndSettle();
      expect(find.text('This route could not be opened.'), findsOneWidget);
    });
  });
}
