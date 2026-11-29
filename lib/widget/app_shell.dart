import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import './app_navbar.dart';

/// Holds the current tab and the bottom navigation bar.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppNavBar(navigationShell: navigationShell),
    );
  }
}
