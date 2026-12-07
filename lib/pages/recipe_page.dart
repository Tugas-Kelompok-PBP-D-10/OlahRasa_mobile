import 'package:flutter/material.dart';

import '../models/recipe_models.dart';
import '../services/recipe_api.dart';
import 'recipe_detail_page.dart';
import 'recipe_submission_page.dart';

class RecipePage extends StatefulWidget {
  const RecipePage({super.key});

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  final RecipeApi _api = RecipeApi();
  final TextEditingController _searchController = TextEditingController();
  late Future<List<Recipe>> _recipesFuture;
  List<Recipe> _externalRecipes = const [];
  String? _externalSearchQuery;
  String? _externalSearchError;
  bool _searchingExternal = false;

  @override
  void initState() {
    super.initState();
    _recipesFuture = _api.fetchRecipes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _api.close();
    super.dispose();
  }

  Future<void> _refresh() async {
    final nextFuture = _api.fetchRecipes();
    setState(() => _recipesFuture = nextFuture);
    try {
      await nextFuture;
    } catch (_) {
      // FutureBuilder displays the error and keeps the list refreshable.
    }
  }

  Future<void> _openSubmission() async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => RecipeSubmissionPage(api: _api)),
    );
    if (submitted == true) await _refresh();
  }

  Future<void> _openDetail(Recipe recipe) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RecipeDetailPage(
          api: _api,
          recipeId: recipe.id,
          spoonacular: recipe.isSpoonacular,
        ),
      ),
    );
  }

  Future<void> _searchSpoonacular(String query) async {
    final search = query.trim();
    if (search.isEmpty) return;
    setState(() {
      _searchingExternal = true;
      _externalSearchQuery = search.toLowerCase();
      _externalSearchError = null;
      _externalRecipes = const [];
    });
    try {
      final results = await _api.searchSpoonacular(search);
      if (!mounted) return;
      setState(() => _externalRecipes = results);
    } catch (error) {
      if (!mounted) return;
      setState(() => _externalSearchError = error.toString());
    } finally {
      if (mounted) setState(() => _searchingExternal = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9F6),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openSubmission,
        icon: const Icon(Icons.add),
        label: const Text('Tambah resep'),
        backgroundColor: Theme.of(context).colorScheme.secondary,
      ),
      body: FutureBuilder<List<Recipe>>(
        future: _recipesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _CatalogState(
              icon: Icons.cloud_off_outlined,
              title: 'Katalog belum dapat dimuat',
              message: snapshot.error.toString(),
              onRefresh: _refresh,
            );
          }

          final recipes = snapshot.data ?? const <Recipe>[];
          final query = _searchController.text.trim().toLowerCase();
          final visibleRecipes = query.isEmpty
              ? recipes
              : [
                  ...recipes.where((recipe) {
                    return recipe.title.toLowerCase().contains(query) ||
                        (recipe.description?.toLowerCase().contains(query) ??
                            false);
                  }),
                  if (_externalSearchQuery == query) ..._externalRecipes,
                ];

          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: _CatalogHeader()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {
                        _externalSearchQuery = null;
                        _externalRecipes = const [];
                        _externalSearchError = null;
                      }),
                      onSubmitted: _searchSpoonacular,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Cari nama resep',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isEmpty
                            ? IconButton(
                                tooltip: 'Cari resep dari Spoonacular',
                                onPressed: _searchingExternal
                                    ? null
                                    : () => _searchSpoonacular(
                                        _searchController.text,
                                      ),
                                icon: const Icon(Icons.travel_explore),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Cari resep dari Spoonacular',
                                    onPressed: _searchingExternal
                                        ? null
                                        : () => _searchSpoonacular(
                                            _searchController.text,
                                          ),
                                    icon: _searchingExternal
                                        ? const SizedBox.square(
                                            dimension: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(Icons.travel_explore),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus pencarian',
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _externalSearchQuery = null;
                                        _externalRecipes = const [];
                                        _externalSearchError = null;
                                      });
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                                ],
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_externalSearchError != null && query.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Text(
                        _externalSearchError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                if (visibleRecipes.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _CatalogEmptyState(
                      isSearching: query.isNotEmpty,
                      onAddRecipe: _openSubmission,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 96),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _RecipeCard(
                          recipe: visibleRecipes[index],
                          imageUrl: _api.imageUrlFor(visibleRecipes[index]),
                          onTap: () => _openDetail(visibleRecipes[index]),
                        ),
                        childCount: visibleRecipes.length,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _columnCount(context),
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: _cardAspectRatio(context),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  int _columnCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1100) return 4;
    if (width >= 720) return 3;
    if (width >= 500) return 2;
    return 1;
  }

  double _cardAspectRatio(BuildContext context) =>
      _columnCount(context) == 1 ? 1.58 : 1.02;
}

class _CatalogHeader extends StatelessWidget {
  const _CatalogHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recipe Catalog & Nutrition',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Temukan ide masak dari resep yang tersimpan di OlahRasa.',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final String? imageUrl;
  final VoidCallback onTap;

  const _RecipeCard({
    required this.recipe,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: imageUrl == null
                  ? const _RecipeCardPlaceholder()
                  : Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const _RecipeCardPlaceholder(),
                    ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        recipe.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        if (recipe.totalTimeMinutes != null)
                          _CardMeta(
                            icon: Icons.schedule_outlined,
                            text: '${recipe.totalTimeMinutes} mnt',
                          ),
                        if (recipe.calories != null)
                          _CardMeta(
                            icon: Icons.local_fire_department_outlined,
                            text: '${_formatCardNumber(recipe.calories!)} kcal',
                          ),
                        if (recipe.isSpoonacular)
                          const _CardMeta(
                            icon: Icons.public,
                            text: 'Spoonacular',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardMeta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _CardMeta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: Colors.black54),
      const SizedBox(width: 4),
      Text(text, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _RecipeCardPlaceholder extends StatelessWidget {
  const _RecipeCardPlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFF0F2EF),
    child: const Center(
      child: Icon(
        Icons.restaurant_outlined,
        size: 40,
        color: Color(0xFF98A39D),
      ),
    ),
  );
}

class _CatalogState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Future<void> Function() onRefresh;

  const _CatalogState({
    required this.icon,
    required this.title,
    required this.message,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 90),
        Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        const Text(
          'Tarik layar ke bawah untuk mencoba lagi.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

class _CatalogEmptyState extends StatelessWidget {
  final bool isSearching;
  final VoidCallback onAddRecipe;

  const _CatalogEmptyState({
    required this.isSearching,
    required this.onAddRecipe,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSearching ? Icons.search_off : Icons.menu_book_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            isSearching
                ? 'Resep tidak ditemukan'
                : 'Belum ada resep di katalog',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (!isSearching) ...[
            const SizedBox(height: 8),
            const Text('Bagikan resep pertama ke komunitas OlahRasa.'),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onAddRecipe,
              icon: const Icon(Icons.add),
              label: const Text('Tambah resep'),
            ),
          ],
        ],
      ),
    ),
  );
}

String _formatCardNumber(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();
