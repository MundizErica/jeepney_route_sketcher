import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The bottom tabs shared by Home, Routes, Search and Profile.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.current});

  /// 0 = Home, 1 = Routes, 2 = Search, 3 = Profile.
  final int current;

  static const _paths = ['/home', '/routes', '/search', '/profile'];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: current,
      onDestinationSelected: (index) {
        if (index != current) context.go(_paths[index]);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.route_outlined),
          selectedIcon: Icon(Icons.route),
          label: 'Routes',
        ),
        NavigationDestination(
          icon: Icon(Icons.search),
          selectedIcon: Icon(Icons.search),
          label: 'Search',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
