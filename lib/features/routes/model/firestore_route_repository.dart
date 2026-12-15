import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exceptions.dart';
import 'route_model.dart';
import 'route_repository.dart';

/// Stores routes in Cloud Firestore, in the "routes" collection.
/// One route = one document. The document id is created by Firestore.
class FirestoreRouteRepository implements RouteRepository {
  FirestoreRouteRepository(this._db);

  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> get _routes =>
      _db.collection('routes');

  // ---- CREATE ----
  @override
  Future<RouteModel> create(RouteModel route) async {
    try {
      final doc = _routes.doc(); // new empty document with a new id
      final saved = route.copyWith(id: doc.id);
      await doc.set(saved.toMap()).timeout(_timeout);
      return saved;
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  // ---- READ ----
  @override
  Stream<List<RouteModel>> watchAll() async* {
    try {
      final snapshots =
          _routes.orderBy('createdAt', descending: true).snapshots();
      await for (final snapshot in snapshots) {
        yield snapshot.docs
            .map((doc) => RouteModel.fromMap(doc.id, doc.data()))
            .toList();
      }
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  // ---- UPDATE ----
  @override
  Future<void> update(RouteModel route) async {
    try {
      await _routes.doc(route.id).update(route.toMap()).timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  // ---- DELETE ----
  @override
  Future<void> delete(String id) async {
    try {
      await _routes.doc(id).delete().timeout(_timeout);
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  // ---- DELETE ALL OF ONE USER'S ROUTES ----
  @override
  Future<void> deleteByAuthor(String authorId) async {
    try {
      final snapshot = await _routes
          .where('authorId', isEqualTo: authorId)
          .get()
          .timeout(_timeout);
      await _commitInChunks(snapshot.docs, (batch, ref) => batch.delete(ref));
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  // ---- CHANGE THE "ADDED BY" NAME ----
  @override
  Future<void> renameAuthor(String authorId, String newName) async {
    try {
      final snapshot = await _routes
          .where('authorId', isEqualTo: authorId)
          .get()
          .timeout(_timeout);
      await _commitInChunks(
        snapshot.docs,
        (batch, ref) => batch.update(ref, {'authorName': newName}),
      );
    } catch (error) {
      throw RouteRepositoryException(_friendly(error));
    }
  }

  /// A Firestore batch can hold 500 writes, so big lists are split up.
  Future<void> _commitInChunks(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    void Function(WriteBatch batch, DocumentReference<Map<String, dynamic>> ref)
        apply,
  ) async {
    for (var i = 0; i < docs.length; i += 400) {
      final batch = _db.batch();
      for (final doc in docs.skip(i).take(400)) {
        apply(batch, doc.reference);
      }
      await batch.commit().timeout(_timeout);
    }
  }

  /// Turns a technical error into a message a user can understand.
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
        case 'not-found':
          return 'This route no longer exists. It may have been deleted.';
        default:
          return 'Something went wrong (${error.code}). Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
