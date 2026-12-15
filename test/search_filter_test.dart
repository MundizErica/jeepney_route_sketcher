import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/routes/model/route_model.dart';
import 'package:jeepney_route_sketcher/features/search/view_model/search_view_model.dart';
import 'package:latlong2/latlong.dart';

RouteModel _route(String name, String vehicle, String area, {String code = ''}) {
  return RouteModel(
    id: name,
    name: name,
    code: code,
    vehicleType: vehicle,
    area: area,
    path: [const LatLng(14.6, 121.0), const LatLng(14.61, 121.01)],
    createdAt: DateTime.utc(2026, 12, 1),
  );
}

void main() {
  final routes = [
    _route('Cubao - Quiapo', 'Traditional', 'Metro Manila', code: 'R-014'),
    _route('Davao - Toril', 'Modern', 'Davao'),
    _route('Colon - Lahug', 'E-jeepney', 'Cebu'),
  ];

  test('no filter returns every route', () {
    expect(filterRoutes(routes), hasLength(3));
  });

  test('matching is not case sensitive and uses name, code and area', () {
    expect(filterRoutes(routes, from: 'CUBAO'), hasLength(1));
    expect(filterRoutes(routes, from: 'r-014'), hasLength(1));
    expect(filterRoutes(routes, from: 'cebu').single.name, 'Colon - Lahug');
  });

  test('from and to must both match', () {
    expect(filterRoutes(routes, from: 'cubao', to: 'quiapo'), hasLength(1));
    expect(filterRoutes(routes, from: 'cubao', to: 'toril'), isEmpty);
  });

  test('vehicle type filter works with text', () {
    expect(filterRoutes(routes, vehicleType: 'Modern').single.name,
        'Davao - Toril');
    expect(filterRoutes(routes, from: 'davao', vehicleType: 'Traditional'),
        isEmpty);
  });

  test('blank spaces are ignored', () {
    expect(filterRoutes(routes, from: '   ', to: ' '), hasLength(3));
  });
}
