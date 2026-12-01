import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/app/screens.dart';

void main() {
  test('all 32 prototype screens are listed', () {
    expect(appScreens, hasLength(32));
  });

  test('every screen has a unique path starting with a slash', () {
    final paths = appScreens.map((s) => s.path).toList();
    expect(paths.toSet(), hasLength(paths.length));
    for (final p in paths) {
      expect(p.startsWith('/'), isTrue);
    }
  });
}
