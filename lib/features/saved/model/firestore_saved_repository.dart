import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exceptions.dart';
import 'saved_repository.dart';

/// Stores saved routes in Cloud Firestore:
///   users / {uid} / saved / {routeId}   ->   { savedAt: "2026-12-04T..." }
/// Each user only has access to their own "saved" collection.
class FirestoreSavedRepository implements SavedRepository {
  FirestoreSavedRepository(this._db);

  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> _saved(String uid) =>
      _db.collection('users').doc(uid).collection('saved');

  @override
  Stream<Set<String>> watchSavedIds(String uid) async* {
    try {
      await for (final snapshot in _saved(uid).snapshots()) {
        yield snapshot.docs.map((doc) => doc.id).toSet();
      }
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> save(String uid, String routeId) async {
    try {
      await _saved(uid)
          .doc(routeId)
          .set({'savedAt': DateTime.now().toIso8601String()}).timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> unsave(String uid, String routeId) async {
    try {
      await _saved(uid).doc(routeId).delete().timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> deleteAll(String uid) async {
    try {
      final snapshot = await _saved(uid).get().timeout(_timeout);
      final docs = snapshot.docs;
      for (var i = 0; i < docs.length; i += 400) {
        final batch = _db.batch();
        for (final doc in docs.skip(i).take(400)) {
          batch.delete(doc.reference);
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
