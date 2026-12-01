import 'package:latlong2/latlong.dart';

/// Packs a list of map points into one short text line, and back.
///
/// This is the standard "encoded polyline" format (5 decimal places, about
/// 1 meter). We store a route's path in Firestore as this one string instead
/// of a long list of numbers, so documents stay small and fast.
class PolylineCodec {
  static const int _factor = 100000; // 10^5

  static String encode(List<LatLng> points) {
    final out = StringBuffer();
    var lastLat = 0;
    var lastLng = 0;
    for (final p in points) {
      final lat = (p.latitude * _factor).round();
      final lng = (p.longitude * _factor).round();
      out.write(_encodeValue(lat - lastLat));
      out.write(_encodeValue(lng - lastLng));
      lastLat = lat;
      lastLng = lng;
    }
    return out.toString();
  }

  static List<LatLng> decode(String encoded) {
    final points = <LatLng>[];
    var index = 0;
    var lat = 0;
    var lng = 0;

    int readValue() {
      var shift = 0;
      var result = 0;
      int chunk;
      do {
        chunk = encoded.codeUnitAt(index++) - 63;
        result |= (chunk & 0x1f) << shift;
        shift += 5;
      } while (chunk >= 0x20);
      return (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    }

    while (index < encoded.length) {
      lat += readValue();
      lng += readValue();
      points.add(LatLng(lat / _factor, lng / _factor));
    }
    return points;
  }

  static String _encodeValue(int value) {
    var v = value < 0 ? ~(value << 1) : (value << 1);
    final out = StringBuffer();
    while (v >= 0x20) {
      out.writeCharCode((0x20 | (v & 0x1f)) + 63);
      v >>= 5;
    }
    out.writeCharCode(v + 63);
    return out.toString();
  }
}
