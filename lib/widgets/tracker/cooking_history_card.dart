
import 'package:flutter/material.dart';
import '../../models/cooking_history.dart';
import '../../theme/app_theme.dart';

class CookingHistoryCard extends StatelessWidget {
  final List<CookingHistory> history;

  const CookingHistoryCard({
    super.key,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cooking History',
          style: text.titleLarge?.copyWith(
            color: AppColors.green,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Your latest cooking activities',
          style: text.bodyMedium?.copyWith(
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 16),

        if (history.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.history,
                      size: 36,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada riwayat memasak',
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...history.map(
            (item) => _buildHistoryItem(context, item),
          ),
      ],
    );
  }

  Widget _buildHistoryItem(
    BuildContext context,
    CookingHistory item,
  ) {
    final text = Theme.of(context).textTheme;

    final date = MaterialLocalizations.of(context)
        .formatMediumDate(item.cookedOn);

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: Color(0xFFECE7E2),
        ),
      ),

      child: Padding(
        padding: const EdgeInsets.all(14),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFFCEDE5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.restaurant,
                color: AppColors.orange,
                size: 24,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.recipeName,
                    style: text.titleSmall?.copyWith(
                      color: AppColors.green,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    date,
                    style: text.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'P: ${item.protein}g · '
                    'C: ${item.carbs}g · '
                    'F: ${item.fat}g',
                    style: text.labelMedium?.copyWith(
                      color: AppColors.orange,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    '${item.calories} kcal',
                    style: text.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F1E8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Cooked',
                style: text.labelSmall?.copyWith(
                  color: AppColors.green,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
