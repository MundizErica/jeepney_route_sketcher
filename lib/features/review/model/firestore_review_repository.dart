import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exceptions.dart';
import 'review_repository.dart';
import 'route_suggestion.dart';

/// Stores verifications and suggestions in Cloud Firestore:
///   verifications / {routeId}_{uid}  ->  { routeId, uid, verifiedAt }
///   suggestions   / {id}             ->  { routeId, routeOwnerId, authorId, ... }
/// Both are top-level collections, so all of one user's records can be found
/// (and deleted) with a simple query.
class FirestoreReviewRepository implements ReviewRepository {
  FirestoreReviewRepository(this._db);

  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> get _verifications =>
      _db.collection('verifications');

  CollectionReference<Map<String, dynamic>> get _suggestions =>
      _db.collection('suggestions');

  @override
  Stream<Set<String>> watchVerifiers(String routeId) async* {
    try {
      final snapshots =
          _verifications.where('routeId', isEqualTo: routeId).snapshots();
      await for (final snapshot in snapshots) {
        yield snapshot.docs
            .map((doc) => doc.data()['uid'] as String? ?? '')
            .where((uid) => uid.isNotEmpty)
            .toSet();
      }
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> verify({required String routeId, required String uid}) async {
    try {
      await _verifications.doc('${routeId}_$uid').set({
        'routeId': routeId,
        'uid': uid,
        'verifiedAt': DateTime.now().toIso8601String(),
      }).timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> unverify({required String routeId, required String uid}) async {
    try {
      await _verifications.doc('${routeId}_$uid').delete().timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> submitSuggestion(RouteSuggestion suggestion) async {
    try {
      await _suggestions.doc().set(suggestion.toMap()).timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Stream<List<RouteSuggestion>> watchSuggestions({
    required String routeId,
    required String ownerId,
  }) async* {
    try {
      // Both filters are needed: the rules only allow the route's owner.
      final snapshots = _suggestions
          .where('routeId', isEqualTo: routeId)
          .where('routeOwnerId', isEqualTo: ownerId)
          .snapshots();
      await for (final snapshot in snapshots) {
        final list = snapshot.docs
            .map((doc) => RouteSuggestion.fromMap(doc.id, doc.data()))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        yield list;
      }
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Stream<List<RouteSuggestion>> watchSuggestionsForOwner(
      String ownerId) async* {
    try {
      final snapshots =
          _suggestions.where('routeOwnerId', isEqualTo: ownerId).snapshots();
      await for (final snapshot in snapshots) {
        final list = snapshot.docs
            .map((doc) => RouteSuggestion.fromMap(doc.id, doc.data()))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        yield list;
      }
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> setSuggestionStatus(String id, String status) async {
    try {
      await _suggestions
          .doc(id)
          .update({'status': status}).timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<List<RouteSuggestion>> suggestionsBy(String uid) async {
    try {
      final snapshot = await _suggestions
          .where('authorId', isEqualTo: uid)
          .get()
          .timeout(_timeout);
      return snapshot.docs
          .map((doc) => RouteSuggestion.fromMap(doc.id, doc.data()))
          .toList();
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<Set<String>> verifiedRouteIdsBy(String uid) async {
    try {
      final snapshot = await _verifications
          .where('uid', isEqualTo: uid)
          .get()
          .timeout(_timeout);
      return snapshot.docs
          .map((doc) => doc.data()['routeId'] as String? ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  @override
  Future<void> deleteAllBy(String uid) async {
    try {
      final verified = await _verifications
          .where('uid', isEqualTo: uid)
          .get()
          .timeout(_timeout);
      final suggested = await _suggestions
          .where('authorId', isEqualTo: uid)
          .get()
          .timeout(_timeout);
      final received = await _suggestions
          .where('routeOwnerId', isEqualTo: uid)
          .get()
          .timeout(_timeout);
      final refs = {
        ...verified.docs.map((d) => d.reference),
        ...suggested.docs.map((d) => d.reference),
        ...received.docs.map((d) => d.reference),
      }.toList();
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
