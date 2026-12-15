import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/draw/view_model/draw_view_model.dart';
import 'package:latlong2/latlong.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  DrawViewModel vm() => container.read(drawViewModelProvider.notifier);
  DrawState state() => container.read(drawViewModelProvider);

  test('starts empty and cannot continue', () {
    expect(state().points, isEmpty);
    expect(state().canContinue, isFalse);
  });

  test('adding points updates distance and allows continuing', () {
    vm().addPoint(const LatLng(14.6195, 121.0529)); // Cubao
    expect(state().canContinue, isFalse);
    vm().addPoint(const LatLng(14.5995, 120.9842)); // Quiapo
    expect(state().points, hasLength(2));
    expect(state().canContinue, isTrue);
    expect(state().distanceKm, greaterThan(5));
    expect(state().distanceKm, lessThan(15));
  });

  test('undo removes the last point and clear removes all', () {
    vm().addPoint(const LatLng(14.6, 121.0));
    vm().addPoint(const LatLng(14.61, 121.01));
    vm().undo();
    expect(state().points, hasLength(1));
    vm().clear();
    expect(state().points, isEmpty);
    vm().undo(); // undo on empty must not crash
    expect(state().points, isEmpty);
  });
}
