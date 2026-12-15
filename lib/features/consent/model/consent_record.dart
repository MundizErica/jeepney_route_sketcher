/// The version of the privacy notice the app shows now. When the notice
/// changes, raise this number and every user is asked to accept it again.
const privacyNoticeVersion = '1.1';

/// Proof that a user accepted the privacy notice (RA 10173).
class ConsentRecord {
  const ConsentRecord({required this.version, required this.acceptedAt});

  final String version;
  final DateTime acceptedAt;

  Map<String, Object?> toMap() => {
        'version': version,
        'acceptedAt': acceptedAt.toIso8601String(),
      };

  factory ConsentRecord.fromMap(Map<String, Object?> map) => ConsentRecord(
        version: map['version'] as String? ?? '',
        acceptedAt: DateTime.tryParse(map['acceptedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
