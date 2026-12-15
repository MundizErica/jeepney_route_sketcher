import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/profile/view_model/profile_view_model.dart';
import 'package:jeepney_route_sketcher/features/consent/model/consent_repository.dart';
import 'package:jeepney_route_sketcher/features/consent/view_model/consent_providers.dart';
import 'package:jeepney_route_sketcher/features/review/model/review_repository.dart';
import 'package:jeepney_route_sketcher/features/review/model/route_suggestion.dart';
import 'package:jeepney_route_sketcher/features/review/view_model/review_providers.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_repository.dart';
import 'package:jeepney_route_sketcher/features/routes/view_model/route_providers.dart';
import 'package:jeepney_route_sketcher/features/saved/model/saved_repository.dart';
import 'package:jeepney_route_sketcher/features/saved/view_model/saved_providers.dart';
import 'package:latlong2/latlong.dart';

void main() {
  late InMemoryAuthRepository auth;
  late InMemoryRouteRepository routes;
  late InMemorySavedRepository saved;
  late InMemoryReviewRepository review;
  late InMemoryConsentRepository consent;
  late ProviderContainer container;
  late ProfileViewModel profile;
  late String myId;

  RouteModel route(String name, String authorId, String authorName) => RouteModel(
        id: '',
        name: name,
        authorId: authorId,
        authorName: authorName,
        path: [const LatLng(14.6195, 121.0529), const LatLng(14.5995, 120.9842)],
        createdAt: DateTime(2026, 12, 6),
      );

  setUp(() async {
    auth = InMemoryAuthRepository();
    routes = InMemoryRouteRepository();
    saved = InMemorySavedRepository();
    review = InMemoryReviewRepository();
    consent = InMemoryConsentRepository();

    // Erica signs up, then adds a route. Someone else also has a route.
    final erica = await auth.signUp(
      name: 'Erica',
      email: 'erica@example.com',
      password: 'Passw0rd1',
    );
    myId = erica.uid;
    await routes.create(route('Erica route', myId, 'Erica'));
    final other = await routes.create(route('Other route', 'someone-else', 'Sam'));
    await saved.save(myId, other.id);
    await consent.accept(myId, '1.0');
    // Erica verified Sam's route and sent Sam a note.
    await review.verify(routeId: other.id, uid: myId);
    await review.submitSuggestion(
      RouteSuggestion(
        id: '',
        routeId: other.id,
        routeOwnerId: 'someone-else',
        authorId: myId,
        authorName: 'Erica',
        type: 'wrong_fare',
        message: 'The fare is now 15 pesos.',
        createdAt: DateTime(2026, 12, 6),
      ),
    );

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        routeRepositoryProvider.overrideWithValue(routes),
        savedRepositoryProvider.overrideWithValue(saved),
        reviewRepositoryProvider.overrideWithValue(review),
        consentRepositoryProvider.overrideWithValue(consent),
      ],
    );
    addTearDown(container.dispose);
    profile = container.read(profileViewModelProvider.notifier);
  });

  group('change the name', () {
    test('saves the new name and updates "Added by" on my routes', () async {
      expect(await profile.updateName('  Erica Mae '), isTrue);
      expect(auth.currentUser!.displayName, 'Erica Mae');

      final all = await routes.watchAll().first;
      expect(all.firstWhere((r) => r.name == 'Erica route').authorName,
          'Erica Mae');
      // Another person's route is not touched.
      expect(all.firstWhere((r) => r.name == 'Other route').authorName, 'Sam');
    });

    test('rejects a name that is too short', () async {
      expect(await profile.updateName('E'), isFalse);
      expect(container.read(profileViewModelProvider).error,
          'Use at least 2 characters.');
      expect(auth.currentUser!.displayName, 'Erica');
    });
  });

  group('copy my data', () {
    test('has my account, my routes and my saved routes only', () async {
      final text = await profile.exportMyData();
      expect(text, isNotNull);
      final data = jsonDecode(text!) as Map<String, dynamic>;

      expect(data['account']['email'], 'erica@example.com');
      final names = (data['routesYouAdded'] as List).map((r) => r['name']);
      expect(names, ['Erica route']);
      expect(data['savedRouteIds'], hasLength(1));
      expect(data['routesYouVerified'], hasLength(1));
      expect(data['privacyConsent']['version'], '1.0');
      expect(data['suggestionsYouSent'], hasLength(1));
    });
  });

  group('delete my account', () {
    test('a wrong password deletes nothing', () async {
      expect(await profile.deleteAccount('wrong-password'), isFalse);
      expect(container.read(profileViewModelProvider).error,
          'That password is not correct.');
      expect(auth.currentUser, isNotNull);
      expect(await routes.watchAll().first, hasLength(2));
    });

    test('an empty password asks for the password', () async {
      expect(await profile.deleteAccount(''), isFalse);
      expect(container.read(profileViewModelProvider).error,
          'Enter your password to confirm.');
    });

    test('the right password deletes the account, my routes and my saved list',
        () async {
      expect(await profile.deleteAccount('Passw0rd1'), isTrue);

      expect(auth.currentUser, isNull);
      final left = await routes.watchAll().first;
      expect(left.map((r) => r.name), ['Other route']); // not mine
      expect(await saved.watchSavedIds(myId).first, isEmpty);
      expect(await review.verifiedRouteIdsBy(myId), isEmpty);
      expect(await review.suggestionsBy(myId), isEmpty);
      expect(await consent.watchConsent(myId).first, isNull);
      // The email can be used again for a new account.
      final again = await auth.signUp(
        name: 'Erica',
        email: 'erica@example.com',
        password: 'Passw0rd1',
      );
      expect(again.email, 'erica@example.com');
    });
  });
}
