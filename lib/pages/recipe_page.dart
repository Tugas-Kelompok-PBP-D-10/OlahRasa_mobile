import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../models/recipe_models.dart';
import '../services/django_api_client.dart';
import '../services/recipe_api.dart';
import '../theme/app_theme.dart';
import 'recipe_detail_page.dart';
import 'recipe_submission_page.dart';

class RecipePage extends StatefulWidget {
  const RecipePage({super.key, this.onRequireLogin});

  final VoidCallback? onRequireLogin;

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  late final RecipeApi _api;
  final _searchController = TextEditingController();
  List<Recipe> _recipes = const [];
  List<Recipe> _externalRecipes = const [];
  bool _loading = true;
  bool _searching = false;
  bool _loadingMore = false;
  bool _hasMore = false;
  int? _nextOffset;
  String? _error;
  String? _searchError;
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    _api = RecipeApi(session: context.read<CookieRequest>());
    _loadRecipes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRecipes() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final recipes = await _api.fetchRecipes();
      if (!mounted) return;
      setState(() {
        _recipes = recipes;
        _loading = false;
      });
    } on DjangoApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Resep belum dapat dimuat. Periksa koneksi lalu coba lagi.';
        _loading = false;
      });
    }
  }

  Future<void> _searchExternal() async {
    final query = _searchController.text.trim();
    if (query.length < 2) {
      setState(() {
        _activeQuery = query;
        _externalRecipes = const [];
        _searchError = 'Masukkan sedikitnya 2 karakter untuk mencari.';
        _hasMore = false;
      });
      return;
    }
    setState(() {
      _activeQuery = query;
      _searching = true;
      _searchError = null;
      _externalRecipes = const [];
      _nextOffset = null;
      _hasMore = false;
    });
    try {
      final page = await _api.searchSpoonacular(query);
      if (!mounted) return;
      setState(() {
        _externalRecipes = page.recipes;
        _nextOffset = page.nextOffset;
        _hasMore = page.hasMore;
        _searching = false;
      });
    } on DjangoApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _searchError = error.message;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searchError = 'Pencarian eksternal gagal. Resep lokal tetap tersedia.';
        _searching = false;
      });
    }
  }

  Future<void> _loadMoreExternal() async {
    final offset = _nextOffset;
    if (_loadingMore || !_hasMore || offset == null) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _api.searchSpoonacular(_activeQuery, offset: offset);
      if (!mounted) return;
      setState(() {
        _externalRecipes = [..._externalRecipes, ...page.recipes];
        _nextOffset = page.nextOffset;
        _hasMore = page.hasMore;
        _loadingMore = false;
      });
    } on DjangoApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _searchError = error.message;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searchError = 'Hasil berikutnya gagal dimuat.';
        _loadingMore = false;
      });
    }
  }

  void _openDetail(Recipe recipe) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailPage(
          recipeId: recipe.id,
          external: recipe.isExternal,
          spoonacularId: recipe.spoonacularId,
          isSpoonacularSearchResult: recipe.isSpoonacularSearchResult,
          onRequireLogin: widget.onRequireLogin,
        ),
      ),
    );
  }

  Future<void> _openSubmission() async {
    if (!await _api.hasSession) {
      if (!mounted) return;
      _showLoginMessage();
      return;
    }
    if (!mounted) return;
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => RecipeSubmissionPage(
          api: _api,
          onRequireLogin: widget.onRequireLogin,
        ),
      ),
    );
    if (submitted == true) await _loadRecipes();
  }

  void _showLoginMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Masuk terlebih dahulu untuk mengirim resep.'),
      ),
    );
    widget.onRequireLogin?.call();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadRecipes,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Daftar Resep',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: _openSubmission,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Kirim resep'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Resep yang diterbitkan dari database OlahRasa.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          _buildLocalRecipes(),
          const SizedBox(height: 30),
          Text(
            'Cari resep dari Spoonacular',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.green),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _searchExternal(),
                  decoration: const InputDecoration(
                    hintText: 'Cari menu',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _searching ? null : _searchExternal,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  minimumSize: const Size(58, 54),
                ),
                child: _searching
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.search),
              ),
            ],
          ),
          if (_searchError != null) ...[
            const SizedBox(height: 10),
            Text(
              _searchError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_activeQuery.isNotEmpty &&
              _externalRecipes.isEmpty &&
              !_searching &&
              _searchError == null)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('Tidak ada hasil resep eksternal.'),
            ),
          if (_externalRecipes.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final recipe in _externalRecipes)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RecipeCard(
                  recipe: recipe,
                  onTap: () => _openDetail(recipe),
                ),
              ),
          ],
          if (_hasMore)
            Center(
              child: OutlinedButton(
                onPressed: _loadingMore ? null : _loadMoreExternal,
                child: _loadingMore
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Muat hasil berikutnya'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLocalRecipes() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return _StatusPanel(
        icon: Icons.cloud_off_outlined,
        message: _error!,
        action: OutlinedButton.icon(
          onPressed: _loadRecipes,
          icon: const Icon(Icons.refresh),
          label: const Text('Coba lagi'),
        ),
      );
    }
    if (_recipes.isEmpty) {
      return const _StatusPanel(
        icon: Icons.menu_book_outlined,
        message: 'Belum ada resep yang diterbitkan.',
      );
    }
    return Column(
      children: [
        for (final recipe in _recipes)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: RecipeCard(recipe: recipe, onTap: () => _openDetail(recipe)),
          ),
      ],
    );
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe, required this.onTap});

  final Recipe recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final timeParts = <String>[
      if (recipe.preparationTime != null)
        'Persiapan ${recipe.preparationTime} mnt',
      if (recipe.cookingTime != null) 'Masak ${recipe.cookingTime} mnt',
    ];
    final nutrition = <String>[
      if (recipe.calories != null) '${_formatNutrition(recipe.calories!)} kcal',
      if (recipe.protein != null)
        'Protein ${_formatNutrition(recipe.protein!)} g',
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (recipe.imageUrl.isNotEmpty)
              Image.network(
                recipe.imageUrl,
                width: double.infinity,
                height: 170,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => const _RecipeImagePlaceholder(),
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : const _RecipeImagePlaceholder(),
              )
            else
              const _RecipeImagePlaceholder(),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 13, 15, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          recipe.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: AppColors.green),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right, color: AppColors.green),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _InfoChip(
                        icon: Icons.source_outlined,
                        label: recipe.sourceName.isNotEmpty
                            ? recipe.sourceName
                            : recipe.isExternal
                            ? 'Spoonacular'
                            : 'OlahRasa',
                      ),
                      if (recipe.servings != null)
                        _InfoChip(
                          icon: Icons.people_outline,
                          label: '${recipe.servings} porsi',
                        ),
                      for (final time in timeParts)
                        _InfoChip(icon: Icons.schedule, label: time),
                      for (final item in nutrition)
                        _InfoChip(
                          icon: Icons.monitor_heart_outlined,
                          label: item,
                        ),
                      if (!recipe.isExternal)
                        _InfoChip(
                          icon: Icons.public,
                          label: recipe.isPublished
                              ? 'Terbit'
                              : 'Tidak tersedia',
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
    visualDensity: VisualDensity.compact,
    avatar: Icon(icon, size: 15, color: AppColors.green),
    label: Text(label),
    labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    backgroundColor: const Color(0xFFF0F5F2),
    side: BorderSide.none,
  );
}

class _RecipeImagePlaceholder extends StatelessWidget {
  const _RecipeImagePlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    height: 170,
    width: double.infinity,
    color: const Color(0xFFEAF0ED),
    alignment: Alignment.center,
    child: const Icon(Icons.restaurant_menu, size: 42, color: AppColors.green),
  );
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: const Color(0xFFF7F8F7),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Icon(icon, size: 32, color: AppColors.green),
        const SizedBox(height: 10),
        Text(message, textAlign: TextAlign.center),
        if (action != null) ...[const SizedBox(height: 12), action!],
      ],
    ),
  );
}

String _formatNutrition(double value) => value == value.truncateToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);
