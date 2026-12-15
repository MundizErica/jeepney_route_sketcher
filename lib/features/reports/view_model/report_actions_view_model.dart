import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../auth/view_model/auth_providers.dart';
import '../../routes/model/route_model.dart';
import '../model/report.dart';
import 'report_providers.dart';

/// The "ViewModel" for reporting a route and sending feedback.
/// The state is true while something is being sent, so a double tap does not
/// send twice. Each action returns null on success, or a message that is safe
/// to show to the user.
class ReportActionsViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  Future<String?> reportRoute(RouteModel route, String reason, String details) {
    return _run(() async {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) return 'Please log in to report a route.';
      if (route.authorId == user.uid) {
        return 'This is your route, so you cannot report it.';
      }
      if (!reportReasons.containsKey(reason)) {
        return 'Pick why you are reporting this route.';
      }
      final text = details.trim();
      if (reason == 'other' && text.length < 5) {
        return 'Tell us more (at least 5 characters).';
      }
      if (text.length > 300) return 'Use 300 characters or less.';

      await ref.read(reportRepositoryProvider).submitReport(
            RouteReport(
              id: '',
              routeId: route.id,
              routeName: route.name,
              reporterId: user.uid,
              reporterName: user.shownName,
              reason: reason,
              details: text,
              createdAt: DateTime.now(),
            ),
          );
      return null;
    });
  }

  Future<String?> withdraw(String reportId) {
    return _run(() async {
      await ref.read(reportRepositoryProvider).deleteReport(reportId);
      return null;
    });
  }

  Future<String?> sendFeedback(String category, String message) {
    return _run(() async {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) return 'Please log in to send feedback.';
      if (!feedbackCategories.containsKey(category)) {
        return 'Pick what your feedback is about.';
      }
      final text = message.trim();
      if (text.length < 5) return 'Write at least 5 characters.';
      if (text.length > 500) return 'Use 500 characters or less.';

      await ref.read(reportRepositoryProvider).submitFeedback(
            AppFeedback(
              id: '',
              uid: user.uid,
              name: user.shownName,
              category: category,
              message: text,
              createdAt: DateTime.now(),
            ),
          );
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

final reportActionsProvider =
    NotifierProvider<ReportActionsViewModel, bool>(ReportActionsViewModel.new);
