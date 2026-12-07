class RecipeIngredient {
  final String name;
  final num? amount;
  final String? unit;
  final String? quantityText;

  const RecipeIngredient({
    required this.name,
    this.amount,
    this.unit,
    this.quantityText,
  });

  factory RecipeIngredient.fromJson(dynamic value) {
    if (value is String) {
      return RecipeIngredient(name: value.trim());
    }
    if (value is! Map) {
      return const RecipeIngredient(name: '');
    }

    final rawAmount = value['amount'] ?? value['quantity'];
    final parsedAmount = _parseNumber(rawAmount);
    final rawUnit = value['unit']?.toString().trim();
    final rawQuantityText = value['original']?.toString().trim();

    return RecipeIngredient(
      name: (value['name'] ?? value['ingredient'] ?? '').toString().trim(),
      amount: parsedAmount,
      unit: rawUnit == null || rawUnit.isEmpty ? null : rawUnit,
      quantityText: rawQuantityText == null || rawQuantityText.isEmpty
          ? (rawAmount is String && parsedAmount == null
                ? rawAmount.trim()
                : null)
          : rawQuantityText,
    );
  }

  String? get quantityLabel {
    if (quantityText != null && quantityText!.isNotEmpty) return quantityText;
    if (amount == null && (unit == null || unit!.isEmpty)) return null;
    final amountLabel = amount == null ? '' : _formatNumber(amount!);
    return [
      amountLabel,
      unit,
    ].where((part) => part != null && part.isNotEmpty).join(' ');
  }
}

class Recipe {
  final int id;
  final String title;
  // Retained for the existing Bookmark screen that shares this model.
  final String category;
  final int prepTimeMinutes;
  final bool isSustainable;
  final String? sourceType;
  final String? sourceName;
  final String? description;
  final int? preparationTimeMinutes;
  final int? cookingTimeMinutes;
  final int? servings;
  final String? image;
  final String? imageUrl;
  final double? calories;
  final double? protein;
  final double? carbohydrates;
  final double? fat;
  final String? nutritionBasis;
  final List<RecipeIngredient> ingredients;
  final List<String> instructions;

  const Recipe({
    required this.id,
    required this.title,
    this.category = '',
    this.prepTimeMinutes = 0,
    this.isSustainable = false,
    this.sourceType,
    this.sourceName,
    this.description,
    this.preparationTimeMinutes,
    this.cookingTimeMinutes,
    this.servings,
    this.image,
    this.imageUrl,
    this.calories,
    this.protein,
    this.carbohydrates,
    this.fat,
    this.nutritionBasis,
    this.ingredients = const [],
    this.instructions = const [],
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final rawIngredients = json['ingredients'];
    final ingredients = rawIngredients is List
        ? rawIngredients
              .map(RecipeIngredient.fromJson)
              .where((ingredient) => ingredient.name.isNotEmpty)
              .toList(growable: false)
        : const <RecipeIngredient>[];

    return Recipe(
      id: _parseNumber(json['id'])?.toInt() ?? 0,
      title: json['title']?.toString().trim() ?? '',
      category: _nonEmptyString(json['category']) ?? '',
      prepTimeMinutes:
          _parseNumber(json['preparation_time'] ?? json['cooking_time'])
              ?.toInt() ??
          0,
      isSustainable: json['is_sustainable'] == true,
      sourceType: _nonEmptyString(json['source_type']),
      sourceName: _nonEmptyString(json['source_name']),
      description: _nonEmptyString(json['description']),
      preparationTimeMinutes: _parseNumber(json['preparation_time'])?.toInt(),
      cookingTimeMinutes: _parseNumber(json['cooking_time'])?.toInt(),
      servings: _parseNumber(json['servings'])?.toInt(),
      image: _nonEmptyString(json['image']),
      imageUrl: _nonEmptyString(json['image_url']),
      calories: _parseNumber(json['calories'])?.toDouble(),
      protein: _parseNumber(json['protein'])?.toDouble(),
      carbohydrates: _parseNumber(json['carbohydrates'])?.toDouble(),
      fat: _parseNumber(json['fat'])?.toDouble(),
      nutritionBasis: _nonEmptyString(json['nutrition_basis']),
      ingredients: ingredients,
      instructions: _parseInstructions(json['instructions']),
    );
  }

  int? get totalTimeMinutes {
    final preparation = preparationTimeMinutes;
    final cooking = cookingTimeMinutes;
    if (preparation == null && cooking == null) return null;
    return (preparation ?? 0) + (cooking ?? 0);
  }

  bool get isSpoonacular => sourceType == 'spoonacular';

  static List<String> _parseInstructions(dynamic value) {
    if (value is List) {
      return value
          .map((step) => step.toString().trim())
          .where((step) => step.isNotEmpty)
          .toList(growable: false);
    }
    if (value is String) {
      return value
          .split(RegExp(r'\r?\n'))
          .map((step) => step.trim())
          .where((step) => step.isNotEmpty)
          .toList(growable: false);
    }
    return const [];
  }
}

String? _nonEmptyString(dynamic value) {
  final stringValue = value?.toString().trim();
  return stringValue == null || stringValue.isEmpty ? null : stringValue;
}

num? _parseNumber(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value.trim());
  return null;
}

String _formatNumber(num value) {
  if (value.toDouble() == value.toDouble().roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toString();
}
