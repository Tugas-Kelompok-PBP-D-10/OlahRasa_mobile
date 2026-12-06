
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class AppNavbar extends StatelessWidget
    implements PreferredSizeWidget {
  const AppNavbar({super.key});

  @override
  Size get preferredSize =>
      const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.green,
      foregroundColor: Colors.white,
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      centerTitle: false,
      elevation: 0,

      title: const Text(
        'OlahRasa',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),

      actions: [
        Builder(
          builder: (context) {
            return IconButton(
              tooltip: 'Open menu',
              icon: const Icon(
                Icons.menu,
                size: 30,
              ),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            );
          },
        ),
        const SizedBox(width: 12),
      ],
    );
  }
}
