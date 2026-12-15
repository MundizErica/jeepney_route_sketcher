import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/view_model/auth_providers.dart';
import '../model/report.dart';
import '../model/report_repository.dart';

/// Which report repository the app uses. main.dart sets it when the app
/// starts (Firestore normally). Tests that do not care about reports can leave
/// it alone: it falls back to memory.
final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => InMemoryReportRepository(),
);

/// The reports the logged-in user sent. Empty when nobody is logged in.
final myReportsProvider = StreamProvider<List<RouteReport>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const <RouteReport>[]);
  return ref.watch(reportRepositoryProvider).watchMyReports(user.uid);
});
