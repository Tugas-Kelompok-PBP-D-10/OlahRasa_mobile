class Recipe {
  const Recipe({
    required this.id,
    this.spoonacularId,
    required this.title,
    this.description = '',
    this.imageUrl = '',
    this.preparationTime,
    this.cookingTime,
    this.servings,
    this.sourceType = '',
    this.sourceName = '',
    this.isPublished = true,
    this.calories,
    this.protein,
    this.carbohydrates,
    this.fat,
    this.nutritionBasis = 'unknown',
    this.additionalNutrition = const [],
    this.ingredients = const [],
    this.instructions = const [],
    this.isExternal = false,
    this.isSpoonacularSearchResult = false,
  });

  final int id;
  final int? spoonacularId;
  final String title;
  final String description;
  final String imageUrl;
  final int? preparationTime;
  final int? cookingTime;
  final int? servings;
  final String sourceType;
  final String sourceName;
  final bool isPublished;
  final double? calories;
  final double? protein;
  final double? carbohydrates;
  final double? fat;
  final String nutritionBasis;
  final List<RecipeNutrient> additionalNutrition;
  final List<RecipeIngredient> ingredients;
  final List<String> instructions;
  final bool isExternal;
  final bool isSpoonacularSearchResult;

  bool get isCommunity => sourceType == 'local';

  factory Recipe.fromJson(
    Map<String, dynamic> json, {
    required String baseUrl,
  }) {
    int? asInt(Object? value) =>
        value is num ? value.toInt() : int.tryParse('$value');
    double? asDouble(Object? value) =>
        value is num ? value.toDouble() : double.tryParse('$value');

    final image = _firstString(json, const ['image', 'image_url']);
    final ingredientsValue = json['ingredients'];
    final instructionsValue = json['instructions'];

    return Recipe(
      id: asInt(json['id']) ?? 0,
      spoonacularId: asInt(json['spoonacular_id']),
      title: _firstString(json, const ['title']),
      description: _firstString(json, const ['description']),
      imageUrl: _absoluteUrl(image, baseUrl),
      preparationTime: asInt(json['preparation_time']),
      cookingTime: asInt(json['cooking_time']),
      servings: asInt(json['servings']),
      sourceType: _firstString(json, const ['source_type']),
      sourceName: _firstString(json, const ['source_name']),
      isPublished: json['is_published'] != false,
      calories: asDouble(json['calories']),
      protein: asDouble(json['protein']),
      carbohydrates: asDouble(json['carbohydrates']),
      fat: asDouble(json['fat']),
      nutritionBasis: _firstString(json, const [
        'nutrition_basis',
      ], fallback: 'unknown'),
      additionalNutrition: _parseAdditionalNutrition(
        json['additional_nutrition'],
      ),
      ingredients: _parseIngredients(ingredientsValue),
      instructions: _parseInstructions(instructionsValue),
      isExternal: json['source_type'] == 'spoonacular',
    );
  }

  factory Recipe.fromSpoonacularSearch(
    Map<String, dynamic> json, {
    required String baseUrl,
  }) {
    int? asInt(Object? value) =>
        value is num ? value.toInt() : int.tryParse('$value');
    double? asDouble(Object? value) =>
        value is num ? value.toDouble() : double.tryParse('$value');

    return Recipe(
      id: asInt(json['id']) ?? 0,
      spoonacularId: asInt(json['spoonacular_id']) ?? asInt(json['id']),
      title: _firstString(json, const ['title']),
      imageUrl: _absoluteUrl(
        _firstString(json, const ['image', 'image_url', 'imageUrl']),
        baseUrl,
      ),
      cookingTime: asInt(json['cooking_time']),
      servings: asInt(json['servings']),
      sourceType: 'spoonacular',
      sourceName: 'Spoonacular',
      protein: asDouble(json['protein']),
      isExternal: true,
      isSpoonacularSearchResult: true,
    );
  }

  factory Recipe.fromDetailPayload(
    Map<String, dynamic> payload, {
    required String baseUrl,
    bool external = false,
  }) {
    final rawRecipe = payload['recipe'];
    final recipeJson = rawRecipe is Map
        ? Map<String, dynamic>.from(rawRecipe)
        : payload;
    final nutritionValue = payload['nutrition'];
    final nutrition = nutritionValue is Map
        ? Map<String, dynamic>.from(nutritionValue)
        : const <String, dynamic>{};

    double? nutrient(String name) {
      final value = nutrition[name];
      if (value is Map) {
        final amount = value['value'];
        return amount is num ? amount.toDouble() : double.tryParse('$amount');
      }
      if (value is num) return value.toDouble();
      return double.tryParse('$value');
    }

    final base = Recipe.fromJson({
      ...recipeJson,
      'id': recipeJson['id'] ?? recipeJson['spoonacular_id'],
      'image_url': recipeJson['image'],
      'calories': nutrient('calories'),
      'protein': nutrient('protein'),
      'carbohydrates': nutrient('carbohydrates'),
      'fat': nutrient('fat'),
      'nutrition_basis': nutrition['basis'] ?? 'unknown',
      'additional_nutrition':
          nutrition['additional'] ?? recipeJson['additional_nutrition'],
      'ingredients': payload['ingredients'] ?? recipeJson['ingredients'],
      'instructions': payload['instructions'] ?? recipeJson['instructions'],
    }, baseUrl: baseUrl);

    return Recipe(
      id: base.id,
      spoonacularId: base.spoonacularId ?? (external ? base.id : null),
      title: base.title,
      description: base.description,
      imageUrl: base.imageUrl,
      preparationTime: base.preparationTime,
      cookingTime: base.cookingTime,
      servings: base.servings,
      sourceType: base.sourceType,
      sourceName: base.sourceName,
      isPublished: base.isPublished,
      calories: base.calories,
      protein: base.protein,
      carbohydrates: base.carbohydrates,
      fat: base.fat,
      nutritionBasis: base.nutritionBasis,
      additionalNutrition: base.additionalNutrition,
      ingredients: base.ingredients,
      instructions: base.instructions,
      isExternal: external || base.sourceType == 'spoonacular',
      isSpoonacularSearchResult: external,
    );
  }
}

class RecipeIngredient {
  const RecipeIngredient({
    required this.name,
    this.amount,
    this.unit = '',
    this.original = '',
  });

  final String name;
  final double? amount;
  final String unit;
  final String original;

  String get displayText {
    if (original.trim().isNotEmpty) return original.trim();
    final quantity = amount == null ? '' : _formatNumber(amount!);
    return [
      quantity,
      unit.trim(),
      name.trim(),
    ].where((part) => part.isNotEmpty).join(' ');
  }

  factory RecipeIngredient.fromJson(Object? value) {
    if (value is String) {
      return RecipeIngredient(name: value.trim(), original: value.trim());
    }
    if (value is Map) {
      final data = Map<String, dynamic>.from(value);
      final rawAmount = data['amount'];
      return RecipeIngredient(
        name: _firstString(data, const ['name', 'originalName', 'original']),
        amount: rawAmount is num
            ? rawAmount.toDouble()
            : double.tryParse('$rawAmount'),
        unit: _firstString(data, const ['unit']),
        original: _firstString(data, const ['original']),
      );
    }
    return const RecipeIngredient(name: '');
  }
}

class RecipeNutrient {
  const RecipeNutrient({
    required this.name,
    required this.value,
    this.unit = '',
  });

  final String name;
  final double value;
  final String unit;
}

class SpoonacularSearchPage {
  const SpoonacularSearchPage({
    required this.recipes,
    required this.hasMore,
    this.nextOffset,
  });

  final List<Recipe> recipes;
  final bool hasMore;
  final int? nextOffset;
}

List<RecipeIngredient> _parseIngredients(Object? value) {
  if (value is! List) return const [];
  return value
      .map(RecipeIngredient.fromJson)
      .where((ingredient) => ingredient.name.isNotEmpty)
      .toList();
}

List<RecipeNutrient> _parseAdditionalNutrition(Object? value) {
  if (value is List) {
    return value
        .whereType<Map>()
        .map((raw) {
          final data = Map<String, dynamic>.from(raw);
          final amount = data['value'] ?? data['amount'];
          final parsedAmount = amount is num
              ? amount.toDouble()
              : double.tryParse('$amount');
          return parsedAmount == null
              ? null
              : RecipeNutrient(
                  name: _firstString(data, const ['name'], fallback: 'Nutrisi'),
                  value: parsedAmount,
                  unit: _firstString(data, const ['unit']),
                );
        })
        .whereType<RecipeNutrient>()
        .toList();
  }

  if (value is Map) {
    return value.entries
        .map((entry) {
          final data = entry.value is Map
              ? Map<String, dynamic>.from(entry.value as Map)
              : <String, dynamic>{'value': entry.value};
          final amount = data['value'] ?? data['amount'];
          final parsedAmount = amount is num
              ? amount.toDouble()
              : double.tryParse('$amount');
          return parsedAmount == null
              ? null
              : RecipeNutrient(
                  name: entry.key.toString(),
                  value: parsedAmount,
                  unit: _firstString(data, const ['unit']),
                );
        })
        .whereType<RecipeNutrient>()
        .toList();
  }

  return const [];
}

List<String> _parseInstructions(Object? value) {
  if (value is List) {
    return value
        .map((step) {
          if (step is Map) return '${step['step'] ?? ''}'.trim();
          return '$step'.trim();
        })
        .where((step) => step.isNotEmpty)
        .toList();
  }
  if (value is String) {
    return value
        .split(RegExp(r'[\r\n]+'))
        .map((step) => step.trim())
        .where((step) => step.isNotEmpty)
        .toList();
  }
  return const [];
}

String _firstString(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return fallback;
}

String _absoluteUrl(String value, String baseUrl) {
  if (value.isEmpty) return '';
  final uri = Uri.tryParse(value);
  if (uri == null) return '';
  final resolved = uri.hasScheme
      ? uri
      : Uri.tryParse('$baseUrl/')?.resolveUri(uri);
  if (resolved == null ||
      !{'http', 'https'}.contains(resolved.scheme.toLowerCase()) ||
      resolved.host.isEmpty) {
    return '';
  }
  return resolved.toString();
}

String _formatNumber(double value) =>
    value == value.truncateToDouble() ? value.toInt().toString() : '$value';
