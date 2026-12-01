import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/routes/model/firestore_route_repository.dart';
import 'features/routes/model/route_repository.dart';
import 'features/routes/view_model/route_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Start Firebase. If it fails (for example, "flutterfire configure" was not
  // run yet), the app still opens with temporary in-memory storage and the
  // route list shows a warning, so the problem is easy to see.
  RouteRepository repository;
  String? firebaseError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    repository = FirestoreRouteRepository(FirebaseFirestore.instance);
  } catch (error) {
    firebaseError = error.toString();
    repository = InMemoryRouteRepository();
  }

  // ProviderScope is where all Riverpod providers (our ViewModels) live.
  runApp(
    ProviderScope(
      overrides: [
        routeRepositoryProvider.overrideWithValue(repository),
        firebaseErrorProvider.overrideWithValue(firebaseError),
      ],
      child: const JeepneyApp(),
    ),
  );
}
