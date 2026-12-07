
import 'package:flutter/material.dart';
import '../../voting/models/bookmark_item.dart';

class BookmarkedRecipesCard extends StatelessWidget {
  const BookmarkedRecipesCard({
    super.key,
    required this.items,
    required this.total,
    required this.onOpen,
  });

  final List<BookmarkItem> items;
  final int total;
  final ValueChanged<BookmarkItem> onOpen;

  static const green = Color(0xFF2E6B5E);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.bookmark_outline,
                  color: green,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Bookmarked Recipes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: green.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$total saved',
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Your saved recipes, ready to cook!',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            if (items.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.bookmark_border,
                        size: 40,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 8),
                      Text('No bookmarked recipes yet'),
                      SizedBox(height: 4),
                      Text(
                        'Save your favorite recipes first!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...items.take(3).map(
                (item) => _buildRecipe(item),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipe(BookmarkItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onOpen(item),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: item.imageUrl.isEmpty
                  ? _placeholder()
                  : Image.network(
                      item.imageUrl,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _placeholder(),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (item.cookingTime != null)
                        '${item.cookingTime} min',
                      if (item.servings != null)
                        '${item.servings} servings',
                    ].join(' • '),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  if (item.completed)
                    const Text(
                      '✓ Cooked',
                      style: TextStyle(
                        color: green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: green,
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 64,
      height: 64,
      color: green.withAlpha(25),
      child: const Icon(
        Icons.restaurant,
        color: green,
      ),
    );
  }
}
