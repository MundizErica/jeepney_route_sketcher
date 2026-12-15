import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/reports/model/report.dart';
import 'package:jeepney_route_sketcher/features/reports/model/report_repository.dart';
import 'package:jeepney_route_sketcher/features/reports/view/feedback_screen.dart';
import 'package:jeepney_route_sketcher/features/reports/view/my_reports_screen.dart';
import 'package:jeepney_route_sketcher/features/reports/view/report_problem_screen.dart';
import 'package:jeepney_route_sketcher/features/reports/view_model/report_actions_view_model.dart';
import 'package:jeepney_route_sketcher/features/reports/view_model/report_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:latlong2/latlong.dart';

const _erica = AppUser(uid: 'u1', email: 'erica@example.com', displayName: 'Erica');

/// A route added by Sam. Erica is the one reporting it.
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
  late InMemoryReportRepository repo;

  List<Override> overrides({bool loggedIn = true}) => [
        reportRepositoryProvider.overrideWithValue(repo),
        authRepositoryProvider.overrideWithValue(
          InMemoryAuthRepository(signedIn: loggedIn ? _erica : null),
        ),
      ];

  ProviderContainer makeContainer({bool loggedIn = true}) {
    final c = ProviderContainer(overrides: overrides(loggedIn: loggedIn));
    addTearDown(c.dispose);
    return c;
  }

  setUp(() => repo = InMemoryReportRepository());

  group('report a route', () {
    test('saves the report with the route and the reporter', () async {
      final actions = makeContainer().read(reportActionsProvider.notifier);

      expect(await actions.reportRoute(_samsRoute, 'fake', ''), isNull);

      final mine = await repo.reportsBy('u1');
      expect(mine, hasLength(1));
      expect(mine.first.routeId, 'r1');
      expect(mine.first.routeName, 'Cubao - Quiapo');
      expect(mine.first.reason, 'fake');
      expect(mine.first.status, 'open');
    });

    test('you cannot report your own route', () async {
      final actions = makeContainer().read(reportActionsProvider.notifier);
      expect(
        await actions.reportRoute(_ericasRoute, 'fake', ''),
        'This is your route, so you cannot report it.',
      );
      expect(await repo.reportsBy('u1'), isEmpty);
    });

    test('asks the user to log in', () async {
      final actions =
          makeContainer(loggedIn: false).read(reportActionsProvider.notifier);
      expect(
        await actions.reportRoute(_samsRoute, 'fake', ''),
        'Please log in to report a route.',
      );
    });

    test('checks the reason and the details', () async {
      final actions = makeContainer().read(reportActionsProvider.notifier);
      expect(
        await actions.reportRoute(_samsRoute, 'nonsense', ''),
        'Pick why you are reporting this route.',
      );
      expect(
        await actions.reportRoute(_samsRoute, 'other', 'no'),
        'Tell us more (at least 5 characters).',
      );
      expect(
        await actions.reportRoute(_samsRoute, 'fake', 'x' * 301),
        'Use 300 characters or less.',
      );
      expect(await repo.reportsBy('u1'), isEmpty);
    });

    test('taking a report back removes it', () async {
      final actions = makeContainer().read(reportActionsProvider.notifier);
      await actions.reportRoute(_samsRoute, 'unsafe', '');
      final id = (await repo.reportsBy('u1')).first.id;

      expect(await actions.withdraw(id), isNull);
      expect(await repo.reportsBy('u1'), isEmpty);
    });
  });

  group('feedback', () {
    test('saves the feedback', () async {
      final actions = makeContainer().read(reportActionsProvider.notifier);
      expect(await actions.sendFeedback('idea', 'Add a dark mode please.'),
          isNull);

      final mine = await repo.feedbackBy('u1');
      expect(mine, hasLength(1));
      expect(mine.first.category, 'idea');
      expect(mine.first.name, 'Erica');
    });

    test('checks the category and the length', () async {
      final actions = makeContainer().read(reportActionsProvider.notifier);
      expect(await actions.sendFeedback('nope', 'A long enough note.'),
          'Pick what your feedback is about.');
      expect(await actions.sendFeedback('bug', 'hi'),
          'Write at least 5 characters.');
      expect(await actions.sendFeedback('bug', 'x' * 501),
          'Use 500 characters or less.');
    });

    test('deleting a user removes their reports and feedback', () async {
      final actions = makeContainer().read(reportActionsProvider.notifier);
      await actions.reportRoute(_samsRoute, 'fake', '');
      await actions.sendFeedback('bug', 'Something is broken.');

      await repo.deleteAllBy('u1');

      expect(await repo.reportsBy('u1'), isEmpty);
      expect(await repo.feedbackBy('u1'), isEmpty);
    });
  });

  group('screens', () {
    void useTallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    /// The screen opens at '/'. When it finishes it goes to '/routes' or
    /// '/home', which show a marker text so the test can see it happened.
    Widget app(Widget screen) => ProviderScope(
          overrides: overrides(),
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, __) => screen),
                GoRoute(
                  path: '/routes',
                  builder: (_, __) => const Scaffold(body: Text('ROUTES PAGE')),
                ),
                GoRoute(
                  path: '/home',
                  builder: (_, __) => const Scaffold(body: Text('HOME PAGE')),
                ),
              ],
            ),
          ),
        );

    testWidgets('the report screen sends a report', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(ReportProblemScreen(route: _samsRoute)));
      await tester.pumpAndSettle();

      expect(find.text('Cubao - Quiapo'), findsOneWidget);
      await tester.tap(find.text('Unsafe or misleading'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send report'));
      await tester.pumpAndSettle();

      final mine = await repo.reportsBy('u1');
      expect(mine, hasLength(1));
      expect(mine.first.reason, 'unsafe');
      expect(find.text('ROUTES PAGE'), findsOneWidget);
    });

    testWidgets('the report screen explains when it has no route',
        (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(const ReportProblemScreen(route: null)));
      await tester.pumpAndSettle();
      expect(find.text('Back to routes'), findsOneWidget);
    });

    testWidgets('My reports shows an empty message, then a report',
        (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(const MyReportsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('No reports yet'), findsOneWidget);

      await repo.submitReport(RouteReport(
        id: '',
        routeId: 'r1',
        routeName: 'Cubao - Quiapo',
        reporterId: 'u1',
        reporterName: 'Erica',
        reason: 'fake',
        details: 'I rode here, it does not exist.',
        createdAt: DateTime(2026, 12, 5),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Cubao - Quiapo'), findsOneWidget);
      expect(find.text('Fake or made-up route'), findsOneWidget);
      expect(find.text('Waiting'), findsOneWidget);
    });

    testWidgets('My reports can take a report back', (tester) async {
      useTallScreen(tester);
      await repo.submitReport(RouteReport(
        id: '',
        routeId: 'r1',
        routeName: 'Cubao - Quiapo',
        reporterId: 'u1',
        reporterName: 'Erica',
        reason: 'unsafe',
        details: '',
        createdAt: DateTime(2026, 12, 5),
      ));
      await tester.pumpWidget(app(const MyReportsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Take back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take it back'));
      await tester.pumpAndSettle();

      expect(await repo.reportsBy('u1'), isEmpty);
      expect(find.text('No reports yet'), findsOneWidget);
    });

    testWidgets('the feedback screen checks, then sends', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(const FeedbackScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();
      expect(find.text('Write at least 5 characters.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'The map is great!');
      await tester.tap(find.text('An idea'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      final mine = await repo.feedbackBy('u1');
      expect(mine, hasLength(1));
      expect(mine.first.category, 'idea');
      expect(find.text('HOME PAGE'), findsOneWidget);
    });
  });
}