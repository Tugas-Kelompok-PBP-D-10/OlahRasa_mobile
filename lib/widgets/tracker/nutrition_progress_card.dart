
import 'package:flutter/material.dart';
import '../../models/tracker_dashboard.dart';
import '../../theme/app_theme.dart';

class NutritionProgressCard extends StatelessWidget {
  final List<NutritionProgress> nutrients;

  const NutritionProgressCard({
    super.key,
    required this.nutrients,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Progress',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.green,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Track your weekly nutrition intake',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 16),

        if (nutrients.isEmpty)
          const Text('Belum ada data nutrisi')
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: nutrients.map((nutrient) {
              return Expanded(
                child: _buildNutrientCard(nutrient),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildNutrientCard(NutritionProgress nutrient) {
    final color = _getColor(nutrient.name);

    final hasTarget =
        nutrient.target != null && nutrient.target! > 0;

    final progress = hasTarget
        ? ((nutrient.percent ?? 0) / 100)
            .clamp(0.0, 1.0)
            .toDouble()
        : 0.0;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 16,
        ),
        child: Column(
          children: [
            Icon(
              _getIcon(nutrient.name),
              color: color,
              size: 24,
            ),

            const SizedBox(height: 8),

            Text(
              nutrient.name,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 76,
              ),
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        backgroundColor:
                            const Color(0xFFE8ECE9),
                        color: color,
                      ),
                    ),

                    Text(
                      hasTarget && nutrient.percent != null
                          ? '${nutrient.percent}%'
                          : '-',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              '${nutrient.current} ${nutrient.unit}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.green,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              hasTarget
                  ? 'of ${nutrient.target} ${nutrient.unit}'
                  : 'No target set',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColor(String name) {
  switch (name.toLowerCase()) {
    case 'protein':
      return AppColors.green;

    case 'carbs':
      return AppColors.orange;

    case 'fat':
      return const Color(0xFFD6B645);

    default:
      return AppColors.green;
  }
}

  IconData _getIcon(String name) {
    switch (name.toLowerCase()) {
      case 'protein':
        return Icons.egg_alt;
      case 'carbs':
        return Icons.grain;
      case 'fat':
        return Icons.water_drop;
      default:
        return Icons.restaurant;
    }
  }
}
