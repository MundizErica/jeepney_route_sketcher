import 'dart:async';

import 'consent_record.dart';

/// The only place that knows where consent records are stored.
abstract class ConsentRepository {
  /// The user's consent record, or null if they have not accepted yet.
  /// Sends a new value on every change.
  Stream<ConsentRecord?> watchConsent(String uid);

  /// Saves that the user accepted this version of the privacy notice.
  Future<void> accept(String uid, String version);

  /// Removes the record (account deletion).
  Future<void> delete(String uid);
}

/// Kept in memory. Used by unit tests, and as a fallback when Firebase is
/// not set up. Everything is lost when the app restarts.
class InMemoryConsentRepository implements ConsentRepository {
  final Map<String, ConsentRecord> _records = {};
  final StreamController<String> _changes = StreamController<String>.broadcast();

  @override
  Stream<ConsentRecord?> watchConsent(String uid) async* {
    yield _records[uid];
    await for (final changedUid in _changes.stream) {
      if (changedUid == uid) yield _records[uid];
    }
  }

  @override
  Future<void> accept(String uid, String version) async {
    _records[uid] = ConsentRecord(version: version, acceptedAt: DateTime.now());
    _changes.add(uid);
  }

  @override
  Future<void> delete(String uid) async {
    _records.remove(uid);
    _changes.add(uid);
  }
}
