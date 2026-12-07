
import 'package:flutter/material.dart';
import '../../../models/tracker_dashboard.dart';

class WeeklyActivityCard extends StatelessWidget {
  final List<WeeklyActivity> week;

  const WeeklyActivityCard({
    super.key,
    required this.week,
  });

  @override
  Widget build(BuildContext context) {
    final activeDays = week.where((day) => day.cooked).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weekly Cooking Activity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E6B5E),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Track your cooking progress this week',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: week.map((day) {
                return Expanded(
                  child: _buildDayBar(day),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),
            const Divider(),

            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: Color(0xFF2E6B5E),
                  size: 18,
                ),

                const SizedBox(width: 8),

                Text(
                  '$activeDays of ${week.length} days active',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2E6B5E),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayBar(WeeklyActivity day) {
    final progress =
        (day.percent / 100).clamp(0.0, 1.0).toDouble();

    return Column(
      children: [
        Text(
          '${day.percent}%',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        Container(
          width: 24,
          height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFFE8ECE9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 120 * progress,
              width: 24,
              decoration: BoxDecoration(
                color: const Color(0xFF2E6B5E),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          day.label,
          style: const TextStyle(fontSize: 11),
        ),
      ],
    );
  }
}
