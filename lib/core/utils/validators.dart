import 'package:latlong2/latlong.dart';

/// Input rules for a route. Each function returns an error message,
/// or null when the value is fine. They are used twice: by the form
/// (to show errors under each field) and by the ViewModel (as a safety net).
class RouteValidators {
  static const int minNameLength = 3;
  static const int maxNameLength = 60;
  static const double maxFare = 500;
  static const double maxRouteKm = 100;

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
    const distance = Distance();
    var meters = 0.0;
    for (var i = 1; i < points.length; i++) {
      meters += distance.distance(points[i - 1], points[i]).toDouble();
    }
    final km = meters / 1000;
    if (km > maxRouteKm) {
      return 'This route is about ${km.toStringAsFixed(0)} km long. '
          'A jeepney route is usually under ${maxRouteKm.toStringAsFixed(0)} km. '
          'Zoom in and check that all points are on the same road.';
    }
    return null;
  }
}

/// Input rules for the Sign up, Log in and Forgot password forms.
class AuthValidators {
  static String? name(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter your name.';
    if (text.length < 2) return 'Use at least 2 characters.';
    if (text.length > 40) return 'Use 40 characters or less.';
    return null;
  }

  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter your email.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Enter a valid email, like name@example.com.';
    }
    return null;
  }

  /// At least 8 characters with a letter and a number.
  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Enter a password.';
    if (text.length < 8) return 'Use at least 8 characters.';
    if (!RegExp(r'[A-Za-z]').hasMatch(text) ||
        !RegExp(r'[0-9]').hasMatch(text)) {
      return 'Use letters and numbers.';
    }
    return null;
  }

  /// For the Log in form we only check that something was typed.
  static String? passwordNotEmpty(String? value) {
    if ((value ?? '').isEmpty) return 'Enter your password.';
    return null;
  }

  static String? confirm(String? password, String? confirmation) {
    if ((confirmation ?? '').isEmpty) return 'Type the password again.';
    if (password != confirmation) return 'The passwords do not match.';
    return null;
  }
}
