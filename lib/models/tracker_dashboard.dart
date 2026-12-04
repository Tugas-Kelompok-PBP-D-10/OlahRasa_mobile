
class TrackerDashboard {
  final CookingStreak streak;
  final List<WeeklyActivity> week;
  final List<NutritionProgress> nutrients;
  final List<AchievementBadge> badges;
  final int badgesEarned;

  TrackerDashboard({
    required this.streak,
    required this.week,
    required this.nutrients,
    required this.badges,
    required this.badgesEarned,
  });

  factory TrackerDashboard.fromJson(Map<String, dynamic> json) {
    return TrackerDashboard(
      streak: CookingStreak.fromJson(json['streak']),
      week: (json['week'] as List)
          .map((x) => WeeklyActivity.fromJson(x))
          .toList(),
      nutrients: (json['nutrients'] as List)
          .map((x) => NutritionProgress.fromJson(x))
          .toList(),
      badges: (json['badges'] as List)
          .map((x) => AchievementBadge.fromJson(x))
          .toList(),
      badgesEarned: json['badges_earned'],
    );
  }
}

class CookingStreak {
  final int current;
  final int longest;

  CookingStreak({
    required this.current,
    required this.longest,
  });

  factory CookingStreak.fromJson(Map<String, dynamic> json) {
    return CookingStreak(
      current: json['current'],
      longest: json['longest'],
    );
  }
}

class WeeklyActivity {
  final String label;
  final bool cooked;
  final int percent;

  WeeklyActivity({
    required this.label,
    required this.cooked,
    required this.percent,
  });

  factory WeeklyActivity.fromJson(Map<String, dynamic> json) {
    return WeeklyActivity(
      label: json['label'],
      cooked: json['cooked'],
      percent: json['percent'],
    );
  }
}

class NutritionProgress {
  final String name;
  final num current;
  final num? target;
  final String unit;
  final int? percent;
  final String color;

  NutritionProgress({
    required this.name,
    required this.current,
    required this.target,
    required this.unit,
    required this.percent,
    required this.color,
  });

  factory NutritionProgress.fromJson(Map<String, dynamic> json) {
    return NutritionProgress(
      name: json['name'],
      current: json['current'],
      target: json['target'],
      unit: json['unit'],
      percent: json['percent'],
      color: json['color'],
    );
  }
}

class AchievementBadge {
  final String name;
  final String description;
  final String? icon;
  final bool earned;
  final int progress;

  AchievementBadge({
    required this.name,
    required this.description,
    required this.icon,
    required this.earned,
    required this.progress,
  });

  factory AchievementBadge.fromJson(Map<String, dynamic> json) {
    return AchievementBadge(
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      earned: json['earned'],
      progress: json['progress'],
    );
  }
}
