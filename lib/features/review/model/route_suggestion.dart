/// The kinds of problem a rider can report. The key is what is stored.
const suggestionTypes = {
  'wrong_fare': 'Wrong fare',
  'wrong_path': 'Wrong path',
  'closed': 'No longer runs',
  'other': 'Something else',
};

/// A rider's note that something about a route is wrong.
/// It goes to the person who added the route.
class RouteSuggestion {
  const RouteSuggestion({
    required this.id,
    required this.routeId,
    required this.routeOwnerId,
    required this.authorId,
    required this.authorName,
    required this.type,
    required this.message,
    required this.createdAt,
    this.status = 'open',
  });

  final String id;
  final String routeId;

  /// The person who added the route. Only they can read this suggestion.
  final String routeOwnerId;

  /// The rider who wrote the suggestion.
  final String authorId;
  final String authorName;

  /// One of the keys of [suggestionTypes].
  final String type;
  final String message;
  final DateTime createdAt;
  final String status;

  String get typeLabel => suggestionTypes[type] ?? 'Something else';

  RouteSuggestion copyWith({String? id, String? status}) => RouteSuggestion(
        id: id ?? this.id,
        routeId: routeId,
        routeOwnerId: routeOwnerId,
        authorId: authorId,
        authorName: authorName,
        type: type,
        message: message,
        createdAt: createdAt,
        status: status ?? this.status,
      );

  bool get isOpen => status == 'open';

  Map<String, Object?> toMap() => {
        'routeId': routeId,
        'routeOwnerId': routeOwnerId,
        'authorId': authorId,
        'authorName': authorName,
        'type': type,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
      };

  factory RouteSuggestion.fromMap(String id, Map<String, Object?> map) {
    return RouteSuggestion(
      id: id,
      routeId: map['routeId'] as String? ?? '',
      routeOwnerId: map['routeOwnerId'] as String? ?? '',
      authorId: map['authorId'] as String? ?? '',
      authorName: map['authorName'] as String? ?? '',
      type: map['type'] as String? ?? 'other',
      message: map['message'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      status: map['status'] as String? ?? 'open',
    );
  }
}
