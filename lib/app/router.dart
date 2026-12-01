import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/placeholder_screen.dart';
import '../features/dev/view/dev_index_screen.dart';
import '../features/draw/view/draw_screen.dart';
import '../features/home/view/home_screen.dart';
import '../features/search/view/search_screen.dart';
import '../features/start/view/splash_screen.dart';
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
  '/home': (state) => const HomeScreen(),
  '/draw': (state) => const DrawScreen(),
  '/search': (state) => const SearchScreen(),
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

final GoRouter appRouter = GoRouter(
  // The app starts on the splash screen. The developer screen list is '/'.
  initialLocation: '/splash',
  routes: [
    // The developer screen list. Later, '/' becomes the splash screen.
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
