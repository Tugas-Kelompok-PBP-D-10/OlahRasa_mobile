import 'package:flutter/material.dart';

import '../models/recipe_models.dart';
import '../services/recipe_api.dart';

class RecipeDetailPage extends StatefulWidget {
  final RecipeApi api;
  final int recipeId;
  final bool spoonacular;

  const RecipeDetailPage({
    super.key,
    required this.api,
    required this.recipeId,
    this.spoonacular = false,
  });

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  late Future<Recipe> _recipeFuture;

  @override
  void initState() {
    super.initState();
    _recipeFuture = widget.api.fetchRecipe(
      widget.recipeId,
      spoonacular: widget.spoonacular,
    );
  }

  Future<void> _refresh() async {
    final nextFuture = widget.api.fetchRecipe(
      widget.recipeId,
      spoonacular: widget.spoonacular,
    );
    setState(() => _recipeFuture = nextFuture);
    try {
      await nextFuture;
    } catch (_) {
      // FutureBuilder displays the API error while keeping the page refreshable.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Resep')),
      body: FutureBuilder<Recipe>(
        future: _recipeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 120),
                  const Icon(Icons.cloud_off_outlined, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    snapshot.error?.toString() ??
                        'Detail resep tidak tersedia.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tarik layar ke bawah untuk mencoba lagi.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return _RecipeDetailContent(
            recipe: snapshot.data!,
            imageUrl: widget.api.imageUrlFor(snapshot.data!),
            onRefresh: _refresh,
          );
        },
      ),
    );
  }
}

class _RecipeDetailContent extends StatelessWidget {
  final Recipe recipe;
  final String? imageUrl;
  final Future<void> Function() onRefresh;

  const _RecipeDetailContent({
    required this.recipe,
    required this.imageUrl,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (imageUrl != null)
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const _RecipeImagePlaceholder(),
              ),
            )
          else
            const SizedBox(height: 190, child: _RecipeImagePlaceholder()),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (recipe.sourceName != null) ...[
                  const SizedBox(height: 6),
                  Text('Sumber: ${recipe.sourceName}'),
                ],
                if (recipe.description != null) ...[
                  const SizedBox(height: 10),
                  Text(recipe.description!, style: theme.textTheme.bodyLarge),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (recipe.preparationTimeMinutes != null)
                      _RecipeMetaChip(
                        icon: Icons.schedule_outlined,
                        label: 'Persiapan ${recipe.preparationTimeMinutes} mnt',
                      ),
                    if (recipe.cookingTimeMinutes != null)
                      _RecipeMetaChip(
                        icon: Icons.local_fire_department_outlined,
                        label: 'Masak ${recipe.cookingTimeMinutes} mnt',
                      ),
                    if (recipe.servings != null)
                      _RecipeMetaChip(
                        icon: Icons.people_outline,
                        label: '${recipe.servings} porsi',
                      ),
                  ],
                ),
                if (recipe.ingredients.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _SectionTitle(title: 'Bahan'),
                  const SizedBox(height: 8),
                  ...recipe.ingredients.map(
                    (ingredient) => _IngredientRow(ingredient: ingredient),
                  ),
                ],
                if (recipe.instructions.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  const _SectionTitle(title: 'Cara memasak'),
                  const SizedBox(height: 8),
                  ...recipe.instructions.indexed.map(
                    (entry) => _InstructionRow(
                      number: entry.$1 + 1,
                      instruction: entry.$2,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                const _SectionTitle(title: 'Informasi nutrisi'),
                if (recipe.calories == null &&
                    recipe.protein == null &&
                    recipe.carbohydrates == null &&
                    recipe.fat == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      'Informasi nutrisi belum tersedia untuk resep ini.',
                    ),
                  )
                else ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (recipe.calories != null)
                        _NutritionTile(
                          label: 'Kalori',
                          value: _formatNutrition(recipe.calories!, 'kcal'),
                        ),
                      if (recipe.protein != null)
                        _NutritionTile(
                          label: 'Protein',
                          value: _formatNutrition(recipe.protein!, 'g'),
                        ),
                      if (recipe.carbohydrates != null)
                        _NutritionTile(
                          label: 'Karbohidrat',
                          value: _formatNutrition(recipe.carbohydrates!, 'g'),
                        ),
                      if (recipe.fat != null)
                        _NutritionTile(
                          label: 'Lemak',
                          value: _formatNutrition(recipe.fat!, 'g'),
                        ),
                    ],
                  ),
                  if (recipe.nutritionBasis == 'per_serving')
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text('Nilai nutrisi per porsi.'),
                    )
                  else if (recipe.nutritionBasis == 'whole_recipe')
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text('Nilai nutrisi untuk seluruh resep.'),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeImagePlaceholder extends StatelessWidget {
  const _RecipeImagePlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFF0F2EF),
    child: const Center(
      child: Icon(
        Icons.restaurant_outlined,
        size: 54,
        color: Color(0xFF98A39D),
      ),
    ),
  );
}

class _RecipeMetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _RecipeMetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(icon, size: 18),
    label: Text(label),
    visualDensity: VisualDensity.compact,
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w800),
  );
}

class _IngredientRow extends StatelessWidget {
  final RecipeIngredient ingredient;

  const _IngredientRow({required this.ingredient});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 7, right: 10),
          child: Icon(Icons.circle, size: 7, color: Color(0xFFE0835A)),
        ),
        Expanded(child: Text(ingredient.name)),
        if (ingredient.quantityLabel != null) ...[
          const SizedBox(width: 12),
          Text(
            ingredient.quantityLabel!,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ],
    ),
  );
}

class _InstructionRow extends StatelessWidget {
  final int number;
  final String instruction;

  const _InstructionRow({required this.number, required this.instruction});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: Theme.of(context).colorScheme.primary
              .withValues(alpha: 0.12),
          foregroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            '$number',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(instruction)),
      ],
    ),
  );
}

class _NutritionTile extends StatelessWidget {
  final String label;
  final String value;

  const _NutritionTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 130),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xFFF4F6F3),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}

String _formatNutrition(double value, String unit) {
  final formatted = value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();
  return '$formatted $unit';
}
