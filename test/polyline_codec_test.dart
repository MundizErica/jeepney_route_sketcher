import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/core/utils/polyline_codec.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('PolylineCodec', () {
    // Example from Google's published polyline format documentation.
    final points = [
      const LatLng(38.5, -120.2),
      const LatLng(40.7, -120.95),
      const LatLng(43.252, -126.453),
    ];
    const encoded = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';

    test('encodes the known example', () {
      expect(PolylineCodec.encode(points), encoded);
    });

    test('decodes the known example', () {
      final decoded = PolylineCodec.decode(encoded);
      expect(decoded, hasLength(3));
      for (var i = 0; i < points.length; i++) {
        expect(decoded[i].latitude, closeTo(points[i].latitude, 0.00001));
        expect(decoded[i].longitude, closeTo(points[i].longitude, 0.00001));
      }
    });

    test('empty list gives empty text and back', () {
      expect(PolylineCodec.encode([]), '');
      expect(PolylineCodec.decode(''), isEmpty);
    });

    test('round trip keeps a Metro Manila route', () {
      final route = [
        const LatLng(14.6195, 121.0529),
        const LatLng(14.6091, 121.0223),
        const LatLng(14.5995, 120.9842),
      ];
      final back = PolylineCodec.decode(PolylineCodec.encode(route));
      expect(back, hasLength(3));
      for (var i = 0; i < route.length; i++) {
        expect(back[i].latitude, closeTo(route[i].latitude, 0.00001));
        expect(back[i].longitude, closeTo(route[i].longitude, 0.00001));
      }
    });
  });
}
