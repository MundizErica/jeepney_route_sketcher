import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:latlong2/latlong.dart';

void main() {
  final route = RouteModel(
    id: 'abc',
    name: 'Cubao - Quiapo',
    code: 'R-014',
    vehicleType: 'Modern',
    area: 'Metro Manila',
    fare: 15.5,
    path: [
      const LatLng(14.6195, 121.0529),
      const LatLng(14.6091, 121.0223),
      const LatLng(14.5995, 120.9842),
    ],
    createdAt: DateTime.utc(2026, 11, 29, 8),
  );

  test('toMap and fromMap keep every field', () {
    final back = RouteModel.fromMap('abc', route.toMap());
    expect(back.id, 'abc');
    expect(back.name, 'Cubao - Quiapo');
    expect(back.code, 'R-014');
    expect(back.vehicleType, 'Modern');
    expect(back.area, 'Metro Manila');
    expect(back.fare, 15.5);
    expect(back.path, hasLength(3));
    expect(back.path.first.latitude, closeTo(14.6195, 0.00001));
    expect(back.createdAt, route.createdAt);
  });

  test('copyWith changes only what is given', () {
    final changed = route.copyWith(name: 'New name');
    expect(changed.name, 'New name');
    expect(changed.code, route.code);
    expect(changed.path, route.path);
  });

  test('fromMap survives missing fields', () {
    final back = RouteModel.fromMap('x', <String, Object?>{});
    expect(back.name, '');
    expect(back.path, isEmpty);
    expect(back.fare, 0);
  });

  test('distance is between 5 and 15 km', () {
    expect(route.distanceKm, greaterThan(5));
    expect(route.distanceKm, lessThan(15));
  });
}
