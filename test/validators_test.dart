import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/core/utils/validators.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('name', () {
    test('rejects empty, too short and too long', () {
      expect(RouteValidators.name(null), isNotNull);
      expect(RouteValidators.name('   '), isNotNull);
      expect(RouteValidators.name('ab'), isNotNull);
      expect(RouteValidators.name('a' * 61), isNotNull);
    });
    test('accepts a normal name', () {
      expect(RouteValidators.name('Cubao - Quiapo'), isNull);
    });
  });

  group('code', () {
    test('is optional', () => expect(RouteValidators.code(''), isNull));
    test('accepts R-014', () => expect(RouteValidators.code('R-014'), isNull));
    test('rejects symbols and long codes', () {
      expect(RouteValidators.code('R#14'), isNotNull);
      expect(RouteValidators.code('1234567890123'), isNotNull);
    });
  });

  group('fare', () {
    test('rejects empty, text, zero, negative and too high', () {
      expect(RouteValidators.fare(''), isNotNull);
      expect(RouteValidators.fare('abc'), isNotNull);
      expect(RouteValidators.fare('0'), isNotNull);
      expect(RouteValidators.fare('-5'), isNotNull);
      expect(RouteValidators.fare('501'), isNotNull);
    });
    test('accepts 13 and 13.50', () {
      expect(RouteValidators.fare('13'), isNull);
      expect(RouteValidators.fare('13.50'), isNull);
    });
  });

  group('path', () {
    test('needs at least 2 points', () {
      expect(RouteValidators.path([]), isNotNull);
      expect(RouteValidators.path([LatLng(14.6, 121.0)]), isNotNull);
      expect(
        RouteValidators.path([LatLng(14.6, 121.0), LatLng(14.61, 121.01)]),
        isNull,
      );
    });
  });
}
