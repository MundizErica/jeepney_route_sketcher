import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/app_user.dart';
import '../model/auth_repository.dart';

/// Which auth repository the app uses. main.dart sets it when the app starts
/// (Firebase Auth normally). Tests set it to an in-memory repository.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError(
    'authRepositoryProvider must be overridden in main.dart or in a test.',
  ),
);

/// Changes every time someone signs in or out.
final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// The signed-in user, or null (also null while Firebase is still checking).
final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authStateProvider).valueOrNull,
);
