import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/model/route_model.dart';

/// What the user typed in the search screen.
class SearchFilter {
  const SearchFilter({this.from = '', this.to = '', this.vehicleType});

  final String from;
  final String to;

  /// null means "all vehicle types".
  final String? vehicleType;
}

/// Keeps only the routes that match the filter. Pure function, easy to test.
/// "From" and "To" are both optional. When both are filled, both must match
/// the route's name, code or area (not case sensitive).
List<RouteModel> filterRoutes(
  List<RouteModel> routes, {
  String from = '',
  String to = '',
  String? vehicleType,
}) {
  final fromText = from.trim().toLowerCase();
  final toText = to.trim().toLowerCase();

  bool matches(RouteModel route, String text) {
    if (text.isEmpty) return true;
    return route.name.toLowerCase().contains(text) ||
        route.code.toLowerCase().contains(text) ||
        route.area.toLowerCase().contains(text);
  }

  return routes.where((route) {
    if (vehicleType != null && route.vehicleType != vehicleType) return false;
    return matches(route, fromText) && matches(route, toText);
  }).toList();
}

/// The "ViewModel" of the search screen: holds the filter and its actions.
class SearchViewModel extends Notifier<SearchFilter> {
  @override
  SearchFilter build() => const SearchFilter();

  void setFrom(String value) => state = SearchFilter(
        from: value,
        to: state.to,
        vehicleType: state.vehicleType,
      );

  void setTo(String value) => state = SearchFilter(
        from: state.from,
        to: value,
        vehicleType: state.vehicleType,
      );

  void setVehicleType(String? value) => state = SearchFilter(
        from: state.from,
        to: state.to,
        vehicleType: value,
      );

  void clear() => state = const SearchFilter();
}

final searchProvider = NotifierProvider<SearchViewModel, SearchFilter>(
  SearchViewModel.new,
);
