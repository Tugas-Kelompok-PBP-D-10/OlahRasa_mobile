
import 'package:flutter/material.dart';
import '../../models/tracker_dashboard.dart';
import '../../theme/app_theme.dart';

class AchievementCard extends StatelessWidget {
  final List<AchievementBadge> badges;
  final int badgesEarned;

  const AchievementCard({
    super.key,
    required this.badges,
    required this.badgesEarned,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // HEADER
        Row(
          children: [
            Expanded(
              child: Text(
                'Achievements',
                style: text.titleLarge?.copyWith(
                  color: AppColors.green,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),

            Text(
              '$badgesEarned/${badges.length} Earned',
              style: text.labelMedium?.copyWith(
                color: AppColors.green,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Text(
          'Unlock badges by cooking consistently.',
          style: text.bodyMedium?.copyWith(
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 16),

        // EMPTY STATE
        if (badges.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('Belum ada achievement'),
              ),
            ),
          )
        else
          ...badges.map(
            (badge) => _buildBadgeItem(context, badge),
          ),
      ],
    );
  }

  // BADGE ICON
  IconData _getBadgeIcon(String name) {
    switch (name.toLowerCase()) {
      case 'first cook':
        return Icons.emoji_events;

      case 'consistent chef':
        return Icons.local_fire_department;

      case 'master chef':
        return Icons.restaurant;

      default:
        return Icons.workspace_premium;
    }
  }

  // BADGE ITEM
  Widget _buildBadgeItem(
    BuildContext context,
    AchievementBadge badge,
  ) {
    final text = Theme.of(context).textTheme;

    final progress =
        badge.progress.clamp(0, 100).toDouble();

    final Color iconColor = badge.earned
        ? const Color(0xFFD6A332)
        : Colors.grey;

    final Color progressColor = badge.earned
        ? AppColors.green
        : AppColors.orange;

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
            // ICON
            Container(
              width: 48,
              height: 48,

              decoration: BoxDecoration(
                color: badge.earned
                    ? const Color(0xFFFFF1C9)
                    : const Color(0xFFF0F0F0),

                borderRadius: BorderRadius.circular(12),
              ),

              child: Icon(
                _getBadgeIcon(badge.name),
                color: iconColor,
                size: 28,
              ),
            ),

            const SizedBox(width: 12),

            // BADGE INFORMATION
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          badge.name,
                          style: text.titleMedium?.copyWith(
                            color: AppColors.green,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      Icon(
                        badge.earned
                            ? Icons.check_circle
                            : Icons.lock_outline,

                        color: badge.earned
                            ? AppColors.green
                            : Colors.grey,

                        size: 18,
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Text(
                    badge.description,
                    style: text.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // PROGRESS BAR
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(10),

                          child: LinearProgressIndicator(
                            value: progress / 100,
                            minHeight: 7,
                            backgroundColor:
                                const Color(0xFFECE7E2),

                            valueColor:
                                AlwaysStoppedAnimation<Color>(
                              progressColor,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Text(
                        '${progress.toInt()}%',
                        style: text.labelMedium?.copyWith(
                          color: progressColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
