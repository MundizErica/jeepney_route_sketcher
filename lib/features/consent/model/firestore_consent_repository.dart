import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exceptions.dart';
import 'consent_record.dart';
import 'consent_repository.dart';

/// Stores one consent record per user:
///   consents / {uid}  ->  { version: "1.0", acceptedAt: "2026-12-06T..." }
class FirestoreConsentRepository implements ConsentRepository {
  FirestoreConsentRepository(this._db);

  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 15);

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('consents').doc(uid);

  @override
  Stream<ConsentRecord?> watchConsent(String uid) async* {
    try {
      await for (final snapshot in _doc(uid).snapshots()) {
        final data = snapshot.data();
        yield snapshot.exists && data != null ? ConsentRecord.fromMap(data) : null;
      }
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> accept(String uid, String version) async {
    try {
      await _doc(uid)
          .set(ConsentRecord(version: version, acceptedAt: DateTime.now()).toMap())
          .timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> delete(String uid) async {
    try {
      await _doc(uid).delete().timeout(_timeout);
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
