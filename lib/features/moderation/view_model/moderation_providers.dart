import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/view_model/auth_providers.dart';
import '../../reports/model/report.dart';
import '../../reports/view_model/report_providers.dart';
import '../model/admin_repository.dart';

/// Which admin repository the app uses. main.dart sets it when the app
/// starts. Tests that do not care can leave it alone: nobody is a moderator.
final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => InMemoryAdminRepository(),
);

/// True when the logged-in user is a moderator.
final isAdminProvider = StreamProvider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(false);
  return ref.watch(adminRepositoryProvider).watchIsAdmin(user.uid);
});

/// Every report from every rider. Only a moderator may read them.
final allReportsProvider = StreamProvider<List<RouteReport>>((ref) {
  final isAdmin = ref.watch(isAdminProvider).valueOrNull ?? false;
  if (!isAdmin) return Stream.value(const <RouteReport>[]);
  return ref.watch(reportRepositoryProvider).watchAllReports();
});
