import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin_repository.dart';

/// A user is a moderator when the document admins/{uid} exists.
/// The rules let a user read only their own document, and nobody can write
/// it from the app, so only you (in the Firebase console) can add moderators.
class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<bool> watchIsAdmin(String uid) async* {
    try {
      await for (final snapshot
          in _db.collection('admins').doc(uid).snapshots()) {
        yield snapshot.exists;
      }
    } catch (_) {
      // Cannot check (offline, for example): treat as "not a moderator".
      yield false;
    }
  }
}
