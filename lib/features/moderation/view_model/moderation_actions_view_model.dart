import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../reports/model/report.dart';
import '../../reports/view_model/report_providers.dart';
import '../../routes/view_model/route_providers.dart';
import 'moderation_providers.dart';

/// The "ViewModel" of the Moderation screen. Each action returns null on
/// success, or a message that is safe to show.
class ModerationActionsViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  bool get _isAdmin => ref.read(isAdminProvider).valueOrNull ?? false;

  /// "No action needed": the report is checked and the route stays.
  Future<String?> dismiss(RouteReport report) {
    return _run(() async {
      if (!_isAdmin) return 'Only moderators can do this.';
      await ref
          .read(reportRepositoryProvider)
          .setReportStatus(report.id, 'dismissed');
      return null;
    });
  }

  /// Deletes the route, and marks every open report about it as done.
  Future<String?> removeRoute(RouteReport report) {
    return _run(() async {
      if (!_isAdmin) return 'Only moderators can do this.';
      await ref.read(routeRepositoryProvider).delete(report.routeId);
      final reports = ref.read(reportRepositoryProvider);
      final all = await reports.watchAllReports().first;
      for (final r in all) {
        if (r.routeId == report.routeId && r.status == 'open') {
          await reports.setReportStatus(r.id, 'resolved');
        }
      }
      return null;
    });
  }

  /// Puts a checked report back into the "To check" list.
  Future<String?> reopen(RouteReport report) {
    return _run(() async {
      if (!_isAdmin) return 'Only moderators can do this.';
      await ref.read(reportRepositoryProvider).setReportStatus(report.id, 'open');
      return null;
    });
  }

  Future<String?> _run(Future<String?> Function() action) async {
    if (state) return null; // already working on one
    state = true;
    try {
      return await action();
    } on RouteRepositoryException catch (error) {
      return error.message;
    } catch (_) {
      return 'Something went wrong. Please try again.';
    } finally {
      state = false;
    }
  }
}

final moderationActionsProvider =
    NotifierProvider<ModerationActionsViewModel, bool>(
  ModerationActionsViewModel.new,
);
