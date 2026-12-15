import 'dart:async';

/// Knows who the moderators are. A moderator is a user who has a document in
/// the "admins" collection (you add it by hand in the Firebase console).
abstract class AdminRepository {
  /// True while this user is a moderator. Updates live.
  Stream<bool> watchIsAdmin(String uid);
}

/// Kept in memory. Used by unit tests, and as a fallback when Firebase is not
/// set up. Nobody is a moderator unless the test says so.
class InMemoryAdminRepository implements AdminRepository {
  InMemoryAdminRepository({Set<String> admins = const {}})
      : _admins = {...admins};

  final Set<String> _admins;

  @override
  Stream<bool> watchIsAdmin(String uid) => Stream.value(_admins.contains(uid));
}
