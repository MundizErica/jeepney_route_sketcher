/// The signed-in user. Plain data: no Firebase code here.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName = '',
  });

  final String uid;
  final String email;
  final String displayName;

  /// The name to show in the app. Falls back to the part of the email before @.
  String get shownName {
    if (displayName.trim().isNotEmpty) return displayName.trim();
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : 'Rider';
  }
}
