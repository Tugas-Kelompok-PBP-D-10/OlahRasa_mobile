class NutritionTarget {
  final int proteinG;
  final int carbsG;
  final int fatG;
  final DateTime updatedAt;

  NutritionTarget({
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.updatedAt,
  });

  factory NutritionTarget.fromJson(Map<String, dynamic> json) {
    return NutritionTarget(
      proteinG: json['protein_g'],
      carbsG: json['carbs_g'],
      fatG: json['fat_g'],
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'protein_g': proteinG,
    'carbs_g': carbsG,
    'fat_g': fatG,
  };
}
