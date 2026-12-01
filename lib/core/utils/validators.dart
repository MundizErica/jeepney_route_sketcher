import 'package:latlong2/latlong.dart';

/// Input rules for a route. Each function returns an error message,
/// or null when the value is fine. They are used twice: by the form
/// (to show errors under each field) and by the ViewModel (as a safety net).
class RouteValidators {
  static const int minNameLength = 3;
  static const int maxNameLength = 60;
  static const double maxFare = 500;

  static String? name(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter a route name.';
    if (text.length < minNameLength) {
      return 'Use at least $minNameLength characters.';
    }
    if (text.length > maxNameLength) {
      return 'Use $maxNameLength characters or less.';
    }
    return null;
  }

  /// The signboard code is optional, for example "R-014".
  static String? code(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    if (!RegExp(r'^[A-Za-z0-9\- ]{1,12}$').hasMatch(text)) {
      return 'Use letters, numbers and dashes only (up to 12 characters).';
    }
    return null;
  }

  static String? fare(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter the fare.';
    final number = double.tryParse(text);
    if (number == null) return 'The fare must be a number.';
    if (number <= 0) return 'The fare must be more than 0.';
    if (number > maxFare) return 'The fare looks too high (up to ${maxFare.toStringAsFixed(0)}).';
    return null;
  }

  static String? path(List<LatLng> points) {
    if (points.length < 2) return 'Draw at least 2 points on the map first.';
    return null;
  }
}
