import 'package:flutter/material.dart';

import '../widgets/app_navbar.dart';
import '../widgets/app_drawer.dart';

import 'bookmark_page.dart';
import 'recipe_page.dart';
import 'inventory_page.dart';
import 'tracker_page.dart';
import 'authentication_page.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _selectedIndex = 0;

  List<Widget> get _pages => [
    RecipePage(onRequireLogin: () => _selectPage(5)),
    BookmarkPage(onRequireLogin: () => _selectPage(5)),
    InventoryPage(),
    TrackerPage(),
    const Center(child: Text('Halaman Modul Lain (Dummy / Placeholder)')),
    const AuthenticationPage(),
  ];

  void _selectPage(int index) {
    if (!mounted) return;
    setState(() => _selectedIndex = index);
  }

  final List<AppMenuItem> _menuItems = const [
    AppMenuItem(label: 'Recipes', icon: Icons.restaurant_menu),
    AppMenuItem(label: 'Bookmark', icon: Icons.bookmark),
    AppMenuItem(label: 'Inventory', icon: Icons.inventory),
    AppMenuItem(label: 'Tracker', icon: Icons.track_changes),
    AppMenuItem(label: 'Lainnya', icon: Icons.grid_view),
    AppMenuItem(label: 'Account', icon: Icons.person),
  ];

  void _onPageSelected(int index) {
    _selectPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppNavbar(),

      endDrawer: AppDrawer(
        items: _menuItems,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onPageSelected,
      ),

      body: _pages[_selectedIndex],
    );
  }
}
