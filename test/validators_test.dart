import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/core/utils/validators.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('AuthValidators', () {
    test('email', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('abc'), isNotNull);
      expect(AuthValidators.email('a@b'), isNotNull);
      expect(AuthValidators.email('erica@example.com'), isNull);
    });
    test('password needs 8 characters with letters and numbers', () {
      expect(AuthValidators.password(''), isNotNull);
      expect(AuthValidators.password('abc123'), isNotNull);
      expect(AuthValidators.password('abcdefgh'), isNotNull);
      expect(AuthValidators.password('12345678'), isNotNull);
      expect(AuthValidators.password('abcd1234'), isNull);
    });
    test('confirm must match', () {
      expect(AuthValidators.confirm('abcd1234', ''), isNotNull);
      expect(AuthValidators.confirm('abcd1234', 'abcd12345'), isNotNull);
      expect(AuthValidators.confirm('abcd1234', 'abcd1234'), isNull);
    });
    test('name', () {
      expect(AuthValidators.name(' '), isNotNull);
      expect(AuthValidators.name('E'), isNotNull);
      expect(AuthValidators.name('Erica Mae'), isNull);
    });
  });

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

  group('path length', () {
    test('rejects a route that is far too long', () {
      // Davao to Manila is about 950 km.
      final tooLong = [const LatLng(7.0731, 125.6128), const LatLng(14.6, 121.0)];
      expect(RouteValidators.path(tooLong), contains('km long'));
    });
    test('accepts a normal city route', () {
      final normal = [const LatLng(7.0731, 125.6128), const LatLng(7.09, 125.62)];
      expect(RouteValidators.path(normal), isNull);
    });
  });

  group('path', () {
    test('needs at least 2 points', () {
      expect(RouteValidators.path([]), isNotNull);
      expect(RouteValidators.path([const LatLng(14.6, 121.0)]), isNotNull);
      expect(
        RouteValidators.path([const LatLng(14.6, 121.0), const LatLng(14.61, 121.01)]),
        isNull,
      );
    });
  });
}
