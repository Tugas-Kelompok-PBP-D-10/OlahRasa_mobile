
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppMenuItem {
  final String label;
  final IconData icon;

  const AppMenuItem({
    required this.label,
    required this.icon,
  });
}

class AppDrawer extends StatelessWidget {
  final List<AppMenuItem> items;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const AppDrawer({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              color: AppColors.green,
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'OlahRasa',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];

                  return ListTile(
                    leading: Icon(item.icon),
                    title: Text(item.label),
                    selected: selectedIndex == index,
                    selectedColor: AppColors.green,
                    selectedTileColor:
                        AppColors.green.withValues(
                          alpha: 0.12,
                        ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      onDestinationSelected(index);
                    },
                  );
                },
              ),
            ),

            const Divider(),

            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'OlahRasa © 2026',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
