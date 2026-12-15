import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/notifications/view/notifications_screen.dart';
import 'package:jeepney_route_sketcher/features/notifications/view_model/notification_actions_view_model.dart';
import 'package:jeepney_route_sketcher/features/review/model/review_repository.dart';
import 'package:jeepney_route_sketcher/features/review/model/route_suggestion.dart';
import 'package:jeepney_route_sketcher/features/review/view_model/review_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:latlong2/latlong.dart';

const _erica = AppUser(uid: 'u1', email: 'erica@example.com', displayName: 'Erica');

RouteSuggestion _note({
  String owner = 'u1',
  String author = 'sam',
  String message = 'The fare is now 15 pesos.',
  DateTime? at,
}) =>
    RouteSuggestion(
      id: '',
      routeId: 'r1',
      routeOwnerId: owner,
      authorId: author,
      authorName: 'Sam',
      type: 'wrong_fare',
      message: message,
      createdAt: at ?? DateTime(2026, 12, 5),
    );

void main() {
  late InMemoryReviewRepository review;
  late InMemoryRouteRepository routes;

  List<Override> overrides() => [
        authRepositoryProvider
            .overrideWithValue(InMemoryAuthRepository(signedIn: _erica)),
        reviewRepositoryProvider.overrideWithValue(review),
        routeRepositoryProvider.overrideWithValue(routes),
      ];

  setUp(() {
    review = InMemoryReviewRepository();
    routes = InMemoryRouteRepository();
  });

  group('inbox', () {
    test('only notes about my routes are in my inbox, newest first', () async {
      await review.submitSuggestion(_note(at: DateTime(2026, 12, 1)));
      await review.submitSuggestion(
          _note(message: 'A newer note here.', at: DateTime(2026, 12, 4)));
      await review.submitSuggestion(_note(owner: 'someone-else'));

      final c = ProviderContainer(overrides: overrides());
      addTearDown(c.dispose);
      await c.read(authStateProvider.future); // wait until the user is known
      c.listen(myInboxProvider, (_, __) {});
      final list = await c.read(myInboxProvider.future);

      expect(list, hasLength(2));
      expect(list.first.message, 'A newer note here.');
    });

    test('the bell counts only the open notes', () async {
      await review.submitSuggestion(_note());
      await review.submitSuggestion(_note(message: 'Another note.'));

      final c = ProviderContainer(overrides: overrides());
      addTearDown(c.dispose);
      await c.read(authStateProvider.future); // wait until the user is known
      c.listen(myInboxProvider, (_, __) {});
      await c.read(myInboxProvider.future);
      expect(c.read(openInboxCountProvider), 2);

      final first = (await c.read(myInboxProvider.future)).first;
      await c
          .read(notificationActionsProvider.notifier)
          .setDone(first.id, done: true);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(openInboxCountProvider), 1);

      await c
          .read(notificationActionsProvider.notifier)
          .setDone(first.id, done: false);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(openInboxCountProvider), 2);
    });

    test('deleting a user removes the notes they received too', () async {
      await review.submitSuggestion(_note());
      await review.submitSuggestion(_note(owner: 'sam', author: 'u1'));

      await review.deleteAllBy('u1');

      expect(await review.watchSuggestionsForOwner('u1').first, isEmpty);
      expect(await review.suggestionsBy('u1'), isEmpty);
    });
  });

  group('notifications screen', () {
    void useTallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    Widget app() => ProviderScope(
          overrides: overrides(),
          child: const MaterialApp(home: NotificationsScreen()),
        );

    testWidgets('shows a friendly message when the inbox is empty',
        (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('No notifications yet'), findsOneWidget);
    });

    testWidgets('shows a note with the route name, then marks it done',
        (tester) async {
      useTallScreen(tester);
      final saved = await routes.create(RouteModel(
        id: '',
        name: 'Cubao - Quiapo',
        authorId: 'u1',
        authorName: 'Erica',
        path: [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)],
        createdAt: DateTime(2026, 12, 1),
      ));
      await review.submitSuggestion(RouteSuggestion(
        id: '',
        routeId: saved.id,
        routeOwnerId: 'u1',
        authorId: 'sam',
        authorName: 'Sam',
        type: 'wrong_fare',
        message: 'The fare is now 15 pesos.',
        createdAt: DateTime(2026, 12, 5),
      ));

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.text('Cubao - Quiapo'), findsOneWidget);
      expect(find.text('Wrong fare'), findsOneWidget);
      expect(find.text('The fare is now 15 pesos.'), findsOneWidget);
      expect(find.text('New (1)'), findsOneWidget);

      await tester.tap(find.text('Mark as done'));
      await tester.pumpAndSettle();

      expect(find.text('New (0)'), findsOneWidget);
      expect(find.text('Done (1)'), findsOneWidget);
      expect(find.text('Move back to new'), findsOneWidget);
    });
  });
}