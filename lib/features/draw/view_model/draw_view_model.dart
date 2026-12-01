import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

/// Everything the draw screen needs to show.
class DrawState {
  const DrawState({this.points = const []});

  final List<LatLng> points;

  /// The user can continue to the details form with 2 or more points.
  bool get canContinue => points.length >= 2;

  /// Straight-line distance along the drawn points, in kilometers.
  double get distanceKm {
    const distance = Distance();
    var meters = 0.0;
    for (var i = 1; i < points.length; i++) {
      meters += distance.distance(points[i - 1], points[i]).toDouble();
    }
    return meters / 1000;
  }
}

/// The "ViewModel" in MVVM: holds the drawn points and the actions.
/// It knows nothing about widgets or the map. The route form reads the points
/// from here when the user publishes a new route.
class DrawViewModel extends Notifier<DrawState> {
  @override
  DrawState build() => const DrawState();

  void addPoint(LatLng point) {
    state = DrawState(points: [...state.points, point]);
  }

  void undo() {
    if (state.points.isEmpty) return;
    state = DrawState(
      points: state.points.sublist(0, state.points.length - 1),
    );
  }

  void clear() {
    state = const DrawState();
  }
}

final drawViewModelProvider = NotifierProvider<DrawViewModel, DrawState>(
  DrawViewModel.new,
);
