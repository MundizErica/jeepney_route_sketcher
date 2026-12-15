import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/auth/model/auth_repository.dart';
import 'features/auth/model/firebase_auth_repository.dart';
import 'features/auth/view_model/auth_providers.dart';
import 'features/consent/model/consent_repository.dart';
import 'features/consent/model/firestore_consent_repository.dart';
import 'features/consent/view_model/consent_providers.dart';
import 'features/moderation/model/admin_repository.dart';
import 'features/moderation/model/firestore_admin_repository.dart';
import 'features/moderation/view_model/moderation_providers.dart';
import 'features/reports/model/firestore_report_repository.dart';
import 'features/reports/model/report_repository.dart';
import 'features/reports/view_model/report_providers.dart';
import 'features/review/model/firestore_review_repository.dart';
import 'features/review/model/review_repository.dart';
import 'features/review/view_model/review_providers.dart';
import 'features/routes/model/firestore_route_repository.dart';
import 'features/routes/model/route_repository.dart';
import 'features/routes/view_model/route_providers.dart';
import 'features/saved/model/firestore_saved_repository.dart';
import 'features/saved/model/saved_repository.dart';
import 'features/saved/view_model/saved_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Start Firebase. If it fails (for example, "flutterfire configure" was not
  // run yet), the app still opens with temporary in-memory storage and the
  // route list shows a warning, so the problem is easy to see.
  RouteRepository repository;
  AuthRepository authRepository;
  SavedRepository savedRepository;
  ReviewRepository reviewRepository;
  ConsentRepository consentRepository;
  ReportRepository reportRepository;
  AdminRepository adminRepository;
  String? firebaseError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    repository = FirestoreRouteRepository(FirebaseFirestore.instance);
    authRepository = FirebaseAuthRepository(FirebaseAuth.instance);
    savedRepository = FirestoreSavedRepository(FirebaseFirestore.instance);
    reviewRepository = FirestoreReviewRepository(FirebaseFirestore.instance);
    consentRepository = FirestoreConsentRepository(FirebaseFirestore.instance);
    reportRepository = FirestoreReportRepository(FirebaseFirestore.instance);
    adminRepository = FirestoreAdminRepository(FirebaseFirestore.instance);
  } catch (error) {
    firebaseError = error.toString();
    repository = InMemoryRouteRepository();
    authRepository = InMemoryAuthRepository();
    savedRepository = InMemorySavedRepository();
    reviewRepository = InMemoryReviewRepository();
    consentRepository = InMemoryConsentRepository();
    reportRepository = InMemoryReportRepository();
    adminRepository = InMemoryAdminRepository();
  }

  // ProviderScope is where all Riverpod providers (our ViewModels) live.
  runApp(
    ProviderScope(
      overrides: [
        routeRepositoryProvider.overrideWithValue(repository),
        authRepositoryProvider.overrideWithValue(authRepository),
        savedRepositoryProvider.overrideWithValue(savedRepository),
        reviewRepositoryProvider.overrideWithValue(reviewRepository),
        consentRepositoryProvider.overrideWithValue(consentRepository),
        reportRepositoryProvider.overrideWithValue(reportRepository),
        adminRepositoryProvider.overrideWithValue(adminRepository),
        firebaseErrorProvider.overrideWithValue(firebaseError),
      ],
      child: const JeepneyApp(),
    ),
  );
}
