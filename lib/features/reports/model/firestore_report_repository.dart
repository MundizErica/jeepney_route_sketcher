import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exceptions.dart';
import 'report.dart';
import 'report_repository.dart';

/// Stores reports and feedback in Cloud Firestore:
///   reports  / {id}  ->  { routeId, routeName, reporterId, reason, ... }
///   feedback / {id}  ->  { uid, name, category, message, createdAt }
class FirestoreReportRepository implements ReportRepository {
  FirestoreReportRepository(this._db);

  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> get _reports =>
      _db.collection('reports');

  CollectionReference<Map<String, dynamic>> get _feedback =>
      _db.collection('feedback');

  @override
  Future<void> submitReport(RouteReport report) async {
    try {
      await _reports.doc().set(report.toMap()).timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Stream<List<RouteReport>> watchMyReports(String uid) async* {
    try {
      final snapshots =
          _reports.where('reporterId', isEqualTo: uid).snapshots();
      await for (final snapshot in snapshots) {
        yield snapshot.docs
            .map((doc) => RouteReport.fromMap(doc.id, doc.data()))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Stream<List<RouteReport>> watchAllReports() async* {
    try {
      await for (final snapshot in _reports.snapshots()) {
        yield snapshot.docs
            .map((doc) => RouteReport.fromMap(doc.id, doc.data()))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> setReportStatus(String id, String status) async {
    try {
      await _reports.doc(id).update({'status': status}).timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> deleteReport(String id) async {
    try {
      await _reports.doc(id).delete().timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> submitFeedback(AppFeedback feedback) async {
    try {
      await _feedback.doc().set(feedback.toMap()).timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<List<RouteReport>> reportsBy(String uid) async {
    try {
      final snapshot = await _reports
          .where('reporterId', isEqualTo: uid)
          .get()
          .timeout(_timeout);
      return snapshot.docs
          .map((doc) => RouteReport.fromMap(doc.id, doc.data()))
          .toList();
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<List<AppFeedback>> feedbackBy(String uid) async {
    try {
      final snapshot =
          await _feedback.where('uid', isEqualTo: uid).get().timeout(_timeout);
      return snapshot.docs
          .map((doc) => AppFeedback.fromMap(doc.id, doc.data()))
          .toList();
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> deleteAllBy(String uid) async {
    try {
      final reports = await _reports
          .where('reporterId', isEqualTo: uid)
          .get()
          .timeout(_timeout);
      final feedback =
          await _feedback.where('uid', isEqualTo: uid).get().timeout(_timeout);
      final refs = [
        ...reports.docs.map((d) => d.reference),
        ...feedback.docs.map((d) => d.reference),
      ];
      for (var i = 0; i < refs.length; i += 400) {
        final batch = _db.batch();
        for (final ref in refs.skip(i).take(400)) {
          batch.delete(ref);
        }
        await batch.commit().timeout(_timeout);
      }
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  String _friendly(Object error) {
    if (error is TimeoutException) {
      return 'This is taking too long. Check your internet connection and try again.';
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to do this. Check the Firestore rules.';
        case 'unavailable':
          return 'Cannot reach the server. Check your internet connection.';
        default:
          return 'Something went wrong (${error.code}). Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
