import 'dart:async';

import 'report.dart';

/// The only place that knows how reports and feedback are stored.
abstract class ReportRepository {
  Future<void> submitReport(RouteReport report);

  /// The reports this user sent, newest first. Updates live.
  Stream<List<RouteReport>> watchMyReports(String uid);

  Future<void> deleteReport(String id);

  /// Every report from every rider. Only a moderator may read these.
  Stream<List<RouteReport>> watchAllReports();

  /// Sets a report to 'open', 'dismissed' or 'resolved'. Moderators only.
  Future<void> setReportStatus(String id, String status);

  Future<void> submitFeedback(AppFeedback feedback);

  /// Used to copy a user's data.
  Future<List<RouteReport>> reportsBy(String uid);
  Future<List<AppFeedback>> feedbackBy(String uid);

  /// Removes every report and feedback this user sent (account deletion).
  Future<void> deleteAllBy(String uid);
}

/// Kept in memory. Used by unit tests, and as a fallback when Firebase is not
/// set up. Everything is lost when the app restarts.
class InMemoryReportRepository implements ReportRepository {
  final List<RouteReport> _reports = [];
  final List<AppFeedback> _feedback = [];
  int _nextId = 1;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  List<RouteReport> _mine(String uid) => _reports
      .where((r) => r.reporterId == uid)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> submitReport(RouteReport report) async {
    _reports.add(report.copyWith(id: 'report-${_nextId++}'));
    _changes.add(null);
  }

  @override
  Stream<List<RouteReport>> watchMyReports(String uid) async* {
    yield _mine(uid);
    await for (final _ in _changes.stream) {
      yield _mine(uid);
    }
  }

  List<RouteReport> _all() => List.of(_reports)
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Stream<List<RouteReport>> watchAllReports() async* {
    yield _all();
    await for (final _ in _changes.stream) {
      yield _all();
    }
  }

  @override
  Future<void> setReportStatus(String id, String status) async {
    final i = _reports.indexWhere((r) => r.id == id);
    if (i != -1) {
      _reports[i] = _reports[i].copyWith(status: status);
      _changes.add(null);
    }
  }

  @override
  Future<void> deleteReport(String id) async {
    _reports.removeWhere((r) => r.id == id);
    _changes.add(null);
  }

  @override
  Future<void> submitFeedback(AppFeedback feedback) async {
    _feedback.add(feedback.copyWith(id: 'feedback-${_nextId++}'));
  }

  @override
  Future<List<RouteReport>> reportsBy(String uid) async => _mine(uid);

  @override
  Future<List<AppFeedback>> feedbackBy(String uid) async =>
      _feedback.where((f) => f.uid == uid).toList();

  @override
  Future<void> deleteAllBy(String uid) async {
    _reports.removeWhere((r) => r.reporterId == uid);
    _feedback.removeWhere((f) => f.uid == uid);
    _changes.add(null);
  }
}
