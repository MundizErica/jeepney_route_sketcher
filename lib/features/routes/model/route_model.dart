import 'package:latlong2/latlong.dart';

import '../../../core/utils/polyline_codec.dart';

const List<String> vehicleTypes = ['Traditional', 'Modern', 'E-jeepney'];
const List<String> areas = ['Metro Manila', 'Cebu', 'Davao', 'Other'];

/// A jeepney route. This is the "Model" in MVVM: plain data, no Flutter code
/// and no Firebase code.
class RouteModel {
  RouteModel({
    required this.id,
    required this.name,
    required this.path,
    required this.createdAt,
    this.code = '',
    this.vehicleType = 'Traditional',
    this.area = 'Metro Manila',
    this.fare = 13,
    this.authorId = '',
    this.authorName = '',
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  final String id;
  final String name;
  final String code;
  final String vehicleType;
  final String area;
  final double fare;

  /// The user who added the route. Only this user can edit or delete it.
  final String authorId;
  final String authorName;
  final List<LatLng> path;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Straight-line distance along the path, in kilometers.
  double get distanceKm {
    const distance = Distance();
    var meters = 0.0;
    for (var i = 1; i < path.length; i++) {
      meters += distance.distance(path[i - 1], path[i]).toDouble();
    }
    return meters / 1000;
  }

  RouteModel copyWith({
    String? id,
    String? name,
    String? code,
    String? vehicleType,
    String? area,
    double? fare,
    String? authorId,
    String? authorName,
    List<LatLng>? path,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RouteModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      vehicleType: vehicleType ?? this.vehicleType,
      area: area ?? this.area,
      fare: fare ?? this.fare,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      path: path ?? this.path,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// The shape stored in Firestore. The path becomes one text line.
  Map<String, Object?> toMap() => {
        'name': name,
        'code': code,
        'vehicleType': vehicleType,
        'area': area,
        'fare': fare,
        'authorId': authorId,
        'authorName': authorName,
        'path': PolylineCodec.encode(path),
        'distanceKm': double.parse(distanceKm.toStringAsFixed(2)),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory RouteModel.fromMap(String id, Map<String, Object?> map) {
    final created =
        DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now();
    return RouteModel(
      id: id,
      name: map['name'] as String? ?? '',
      code: map['code'] as String? ?? '',
      vehicleType: map['vehicleType'] as String? ?? vehicleTypes.first,
      area: map['area'] as String? ?? areas.first,
      fare: (map['fare'] as num? ?? 0).toDouble(),
      authorId: map['authorId'] as String? ?? '',
      authorName: map['authorName'] as String? ?? '',
      path: PolylineCodec.decode(map['path'] as String? ?? ''),
      createdAt: created,
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? created,
    );
  }
}
