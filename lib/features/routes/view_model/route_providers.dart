import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/route_model.dart';
import '../model/route_repository.dart';

/// Which repository the app uses. main.dart sets it when the app starts
/// (Firestore normally). Tests set it to an in-memory repository.
final routeRepositoryProvider = Provider<RouteRepository>(
  (ref) => throw UnimplementedError(
    'routeRepositoryProvider must be overridden in main.dart or in a test.',
  ),
);

/// Set when Firebase could not start. The route list shows a warning.
final firebaseErrorProvider = Provider<String?>((ref) => null);

/// READ: the live list of routes. Screens use `ref.watch(routesStreamProvider)`
/// and get loading, error and data states for free.
final routesStreamProvider = StreamProvider<List<RouteModel>>(
  (ref) => ref.watch(routeRepositoryProvider).watchAll(),
);
