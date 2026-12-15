import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/app_user.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/moderation/model/admin_repository.dart';
import 'package:jeepney_route_sketcher/features/moderation/view/moderation_screen.dart';
import 'package:jeepney_route_sketcher/features/moderation/view_model/moderation_actions_view_model.dart';
import 'package:jeepney_route_sketcher/features/moderation/view_model/moderation_providers.dart';
import 'package:jeepney_route_sketcher/features/reports/model/report.dart';
import 'package:jeepney_route_sketcher/features/reports/model/report_repository.dart';
import 'package:jeepney_route_sketcher/features/reports/view_model/report_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:latlong2/latlong.dart';

const _mod = AppUser(uid: 'mod', email: 'mod@example.com', displayName: 'Mod');
const _rider = AppUser(uid: 'u1', email: 'erica@example.com', displayName: 'Erica');

RouteReport _report(String routeId, {String reason = 'fake'}) => RouteReport(
      id: '',
      routeId: routeId,
      routeName: 'Cubao - Quiapo',
      reporterId: 'u1',
      reporterName: 'Erica',
      reason: reason,
      details: 'It does not exist.',
      createdAt: DateTime(2026, 12, 5),
    );

void main() {
  late InMemoryReportRepository reports;
  late InMemoryRouteRepository routes;

  List<Override> overrides(AppUser user, {bool admin = true}) => [
        authRepositoryProvider
            .overrideWithValue(InMemoryAuthRepository(signedIn: user)),
        adminRepositoryProvider.overrideWithValue(
          InMemoryAdminRepository(admins: admin ? {'mod'} : {}),
        ),
        reportRepositoryProvider.overrideWithValue(reports),
        routeRepositoryProvider.overrideWithValue(routes),
      ];

  Future<RouteModel> addRoute() => routes.create(RouteModel(
        id: '',
        name: 'Cubao - Quiapo',
        authorId: 'sam',
        authorName: 'Sam',
        path: [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)],
        createdAt: DateTime(2026, 12, 1),
      ));

  /// A container where the moderator is already known (the user and the
  /// admin check arrive a moment after the container starts).
  Future<ProviderContainer> makeContainer(AppUser user,
      {bool admin = true}) async {
    final c = ProviderContainer(overrides: overrides(user, admin: admin));
    addTearDown(c.dispose);
    await c.read(authStateProvider.future);
    c.listen(isAdminProvider, (_, __) {});
    await c.read(isAdminProvider.future);
    return c;
  }

  setUp(() {
    reports = InMemoryReportRepository();
    routes = InMemoryRouteRepository();
  });

  group('actions', () {
    test('a moderator can dismiss a report', () async {
      final route = await addRoute();
      await reports.submitReport(_report(route.id));
      final id = (await reports.reportsBy('u1')).first.id;

      final c = await makeContainer(_mod);
      final report = (await reports.reportsBy('u1')).first;
      expect(await c.read(moderationActionsProvider.notifier).dismiss(report),
          isNull);

      final after = await reports.reportsBy('u1');
      expect(after.firstWhere((r) => r.id == id).status, 'dismissed');
    });

    test('removing a route deletes it and settles every report about it',
        () async {
      final route = await addRoute();
      await reports.submitReport(_report(route.id));
      await reports.submitReport(_report(route.id, reason: 'unsafe'));

      final c = await makeContainer(_mod);
      final first = (await reports.reportsBy('u1')).first;
      expect(await c.read(moderationActionsProvider.notifier).removeRoute(first),
          isNull);

      expect(await routes.watchAll().first, isEmpty);
      final after = await reports.reportsBy('u1');
      expect(after.every((r) => r.status == 'resolved'), isTrue);
    });

    test('a checked report can be put back to "to check"', () async {
      final route = await addRoute();
      await reports.submitReport(_report(route.id));
      final c = await makeContainer(_mod);
      final actions = c.read(moderationActionsProvider.notifier);

      await actions.dismiss((await reports.reportsBy('u1')).first);
      await actions.reopen((await reports.reportsBy('u1')).first);

      expect((await reports.reportsBy('u1')).first.status, 'open');
    });

    test('a normal rider cannot moderate', () async {
      final route = await addRoute();
      await reports.submitReport(_report(route.id));
      final c = await makeContainer(_rider, admin: false);
      final report = (await reports.reportsBy('u1')).first;

      final actions = c.read(moderationActionsProvider.notifier);
      expect(await actions.dismiss(report), 'Only moderators can do this.');
      expect(await actions.removeRoute(report), 'Only moderators can do this.');
      expect(await routes.watchAll().first, hasLength(1));
      expect((await reports.reportsBy('u1')).first.status, 'open');
    });
  });

  group('moderation screen', () {
    void useTallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    Widget app(AppUser user, {bool admin = true}) => ProviderScope(
          overrides: overrides(user, admin: admin),
          child: const MaterialApp(home: ModerationScreen()),
        );

    testWidgets('a normal rider sees "Moderators only"', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(_rider, admin: false));
      await tester.pumpAndSettle();
      expect(find.text('Moderators only'), findsOneWidget);
    });

    testWidgets('a moderator sees an empty message with no reports',
        (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(app(_mod));
      await tester.pumpAndSettle();
      expect(find.text('No reports'), findsOneWidget);
    });

    testWidgets('a moderator checks a report, then removes the route',
        (tester) async {
      useTallScreen(tester);
      final route = await addRoute();
      await reports.submitReport(_report(route.id));

      await tester.pumpWidget(app(_mod));
      await tester.pumpAndSettle();

      expect(find.text('To check (1)'), findsOneWidget);
      expect(find.text('Fake or made-up route'), findsOneWidget);
      expect(find.text('Reported by Erica · 2026-12-05'), findsOneWidget);

      await tester.tap(find.text('Remove route'));
      await tester.pumpAndSettle();
      // The dialog has its own "Remove route" button.
      await tester.tap(find.widgetWithText(TextButton, 'Remove route').last);
      await tester.pumpAndSettle();

      expect(await routes.watchAll().first, isEmpty);
      expect(find.text('To check (0)'), findsOneWidget);
      expect(find.text('Checked (1)'), findsOneWidget);
      expect(find.text('Route removed'), findsOneWidget);
    });

    testWidgets('"No action needed" moves a report to Checked',
        (tester) async {
      useTallScreen(tester);
      final route = await addRoute();
      await reports.submitReport(_report(route.id));

      await tester.pumpWidget(app(_mod));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No action needed'));
      await tester.pumpAndSettle();

      expect(find.text('To check (0)'), findsOneWidget);
      expect(find.text('Checked (1)'), findsOneWidget);
      expect(await routes.watchAll().first, hasLength(1));
    });
  });
}
