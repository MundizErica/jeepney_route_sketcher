/// Why a rider reports a route. The key is what is stored.
const reportReasons = {
  'fake': 'Fake or made-up route',
  'wrong_info': 'Wrong information',
  'unsafe': 'Unsafe or misleading',
  'offensive': 'Offensive name or words',
  'other': 'Something else',
};

/// A rider's report that a route should be checked by a moderator.
class RouteReport {
  const RouteReport({
    required this.id,
    required this.routeId,
    required this.routeName,
    required this.reporterId,
    required this.reporterName,
    required this.reason,
    required this.details,
    required this.createdAt,
    this.status = 'open',
  });

  final String id;
  final String routeId;
  final String routeName;
  final String reporterId;
  final String reporterName;

  /// One of the keys of [reportReasons].
  final String reason;
  final String details;
  final DateTime createdAt;

  /// 'open' until a moderator looks at it.
  final String status;

  String get reasonLabel => reportReasons[reason] ?? 'Something else';

  RouteReport copyWith({String? id, String? status}) => RouteReport(
        id: id ?? this.id,
        routeId: routeId,
        routeName: routeName,
        reporterId: reporterId,
        reporterName: reporterName,
        reason: reason,
        details: details,
        createdAt: createdAt,
        status: status ?? this.status,
      );

  Map<String, Object?> toMap() => {
        'routeId': routeId,
        'routeName': routeName,
        'reporterId': reporterId,
        'reporterName': reporterName,
        'reason': reason,
        'details': details,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
      };

  factory RouteReport.fromMap(String id, Map<String, Object?> map) {
    return RouteReport(
      id: id,
      routeId: map['routeId'] as String? ?? '',
      routeName: map['routeName'] as String? ?? '',
      reporterId: map['reporterId'] as String? ?? '',
      reporterName: map['reporterName'] as String? ?? '',
      reason: map['reason'] as String? ?? 'other',
      details: map['details'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      status: map['status'] as String? ?? 'open',
    );
  }
}

/// What kind of feedback a user sends about the app.
const feedbackCategories = {
  'bug': 'Something is broken',
  'idea': 'An idea',
  'other': 'Something else',
};

/// A note from a user to the app's makers.
class AppFeedback {
  const AppFeedback({
    required this.id,
    required this.uid,
    required this.name,
    required this.category,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String name;
  final String category;
  final String message;
  final DateTime createdAt;

  AppFeedback copyWith({String? id}) => AppFeedback(
        id: id ?? this.id,
        uid: uid,
        name: name,
        category: category,
        message: message,
        createdAt: createdAt,
      );

  Map<String, Object?> toMap() => {
        'uid': uid,
        'name': name,
        'category': category,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppFeedback.fromMap(String id, Map<String, Object?> map) {
    return AppFeedback(
      id: id,
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? 'other',
      message: map['message'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
