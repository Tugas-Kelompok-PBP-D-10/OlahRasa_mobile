
class CookingHistory {
  final int id;
  final String recipeName;
  final DateTime cookedOn;
  final num protein;
  final num carbs;
  final num fat;
  final num calories;

  CookingHistory({
    required this.id,
    required this.recipeName,
    required this.cookedOn,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.calories,
  });

  factory CookingHistory.fromJson(Map<String, dynamic> json) {
    return CookingHistory(
      id: json['id'],
      recipeName: json['recipe_name'],
      cookedOn: DateTime.parse(json['cooked_on']),
      protein: json['protein'],
      carbs: json['carbs'],
      fat: json['fat'],
      calories: json['calories'],
    );
  }
}
