import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/placeholder_screen.dart';
import '../features/auth/view/forgot_password_screen.dart';
import '../features/auth/view/log_in_screen.dart';
import '../features/auth/view/sign_up_screen.dart';
import '../features/auth/view_model/auth_providers.dart';
import '../features/consent/view/consent_screen.dart';
import '../features/consent/view_model/consent_providers.dart';
import '../features/dev/view/dev_index_screen.dart';
import '../features/draw/view/draw_screen.dart';
import '../features/home/view/home_screen.dart';
import '../features/moderation/view/moderation_screen.dart';
import '../features/notifications/view/notifications_screen.dart';
import '../features/profile/view/delete_account_screen.dart';
import '../features/profile/view/edit_profile_screen.dart';
import '../features/profile/view/privacy_data_screen.dart';
import '../features/profile/view/profile_screen.dart';
import '../features/reports/view/feedback_screen.dart';
import '../features/reports/view/my_reports_screen.dart';
import '../features/reports/view/report_problem_screen.dart';
import '../features/review/view/verify_route_screen.dart';
import '../features/saved/view/saved_routes_screen.dart';
import '../features/settings/view/settings_screen.dart';
import '../features/search/view/search_results_screen.dart';
import '../features/search/view/search_screen.dart';
import '../features/start/view/splash_screen.dart';
import '../features/states/view/state_screens.dart';
import '../features/start/view/welcome_screen.dart';
import '../features/routes/model/route_model.dart';
import '../features/routes/view/route_detail_screen.dart';
import '../features/routes/view/route_form_screen.dart';
import '../features/routes/view/routes_screen.dart';
import 'screens.dart';

/// Screens that are really built. Any other path shows a placeholder.
/// When you finish a screen: add it here and set `built: true` in screens.dart.
final Map<String, Widget Function(GoRouterState)> _builtScreens = {
  '/splash': (state) => const SplashScreen(),
  '/welcome': (state) => const WelcomeScreen(),
  '/sign-up': (state) => const SignUpScreen(),
  '/log-in': (state) => const LogInScreen(),
  '/forgot-password': (state) => const ForgotPasswordScreen(),
  '/consent': (state) => const ConsentScreen(),
  '/home': (state) => const HomeScreen(),
  '/draw': (state) => const DrawScreen(),
  '/search': (state) => const SearchScreen(),
  '/results': (state) => const SearchResultsScreen(),
  // Opened with the route to verify.
  '/report-route': (state) {
    final extra = state.extra;
    return VerifyRouteScreen(route: extra is RouteModel ? extra : null);
  },
  '/profile': (state) => const ProfileScreen(),
  '/edit-profile': (state) => const EditProfileScreen(),
  '/privacy-data': (state) => const PrivacyDataScreen(),
  '/settings': (state) => const SettingsScreen(),
  '/favorites': (state) => const SavedRoutesScreen(),
  '/delete-account': (state) => const DeleteAccountScreen(),
  '/notifications': (state) => const NotificationsScreen(),
  // Opened with the route to report.
  '/report-problem': (state) {
    final extra = state.extra;
    return ReportProblemScreen(route: extra is RouteModel ? extra : null);
  },
  '/my-reports': (state) => const MyReportsScreen(),
  '/moderation': (state) => const ModerationScreen(),
  '/feedback': (state) => const FeedbackScreen(),
  '/empty-routes': (state) => const StateScreen(kind: StateKind.emptyRoutes),
  '/empty-results': (state) => const StateScreen(kind: StateKind.emptyResults),
  '/loading': (state) => const StateScreen(kind: StateKind.loading),
  '/offline': (state) => const StateScreen(kind: StateKind.offline),
  // Opened with the route to show.
  '/route-detail': (state) {
    final extra = state.extra;
    return RouteDetailScreen(route: extra is RouteModel ? extra : null);
  },
  '/routes': (state) => const RoutesScreen(),
  // Opened with a RouteModel to edit it, or without one to create a route.
  '/route-form': (state) {
    final extra = state.extra;
    return RouteFormScreen(route: extra is RouteModel ? extra : null);
  },
};

/// Pages anyone can open without logging in.
const _publicPaths = {
  '/',
  '/splash',
  '/welcome',
  '/log-in',
  '/sign-up',
  '/forgot-password',
};

/// Pages only for people who are NOT logged in yet.
const _guestOnlyPaths = {'/welcome', '/log-in', '/sign-up', '/forgot-password'};

/// The router. It watches the login state: logged-out users are sent to
/// Log in, and logged-in users skip the Welcome, Log in and Sign up pages.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStateProvider, (_, __) => refresh.value++);
  ref.listen(consentProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    // The app starts on the splash screen. The developer screen list is '/'.
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      if (auth.isLoading) return null; // Firebase is still checking.
      final loggedIn = auth.valueOrNull != null;
      final path = state.matchedLocation;
      if (!loggedIn) {
        return _publicPaths.contains(path) ? null : '/log-in';
      }
      // Logged in: the privacy notice must be accepted first.
      final consent = ref.read(consentProvider);
      final consentGoes = consentRedirect(
        isLoading: consent.isLoading,
        record: consent.valueOrNull,
        path: path,
      );
      if (consentGoes != null) return consentGoes;
      if (_guestOnlyPaths.contains(path)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const DevIndexScreen()),
      for (final s in appScreens)
        GoRoute(
          path: s.path,
          builder: (context, state) {
            final build = _builtScreens[s.path];
            return build != null
                ? build(state)
                : PlaceholderScreen(title: s.title);
          },
        ),
    ],
  );
});
