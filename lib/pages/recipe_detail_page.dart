import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../models/recipe_models.dart';
import '../services/auth_state.dart';
import '../services/django_api_client.dart';
import '../services/recipe_api.dart';
import '../services/voting_api.dart';
import '../theme/app_theme.dart';
import '../utils/request_id.dart';
import '../voting/models/bookmark_item.dart';
import '../voting/models/vote_summary.dart';
import '../voting/voting_colors.dart';
import '../voting/voting_gateway.dart';
import '../voting/widgets/bookmark_button.dart';
import '../voting/widgets/vote_pill.dart';

Future<void> openRecipeDetail(
  BuildContext context,
  BookmarkItem item, {
  VoidCallback? onRequireLogin,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => RecipeDetailPage(
        recipeId: item.recipeId,
        external: false,
        onRequireLogin: onRequireLogin,
      ),
    ),
  );
}

class RecipeDetailPage extends StatefulWidget {
  const RecipeDetailPage({
    super.key,
    required this.recipeId,
    this.external = false,
    this.spoonacularId,
    this.isSpoonacularSearchResult = false,
    this.onRequireLogin,
  });

  final int recipeId;
  final bool external;
  final int? spoonacularId;
  final bool isSpoonacularSearchResult;
  final VoidCallback? onRequireLogin;

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  late final CookieRequest _session;
  late final RecipeApi _recipeApi;
  late final VotingApi _votingApi;
  Recipe? _recipe;
  VoteSummary _votes = const VoteSummary(score: 0);
  bool _bookmarked = false;
  bool _loading = true;
  bool _voteBusy = false;
  bool _bookmarkBusy = false;
  bool _cookingBusy = false;
  bool _confirmedCooking = false;
  String? _error;
  int _cookingCount = 0;
  String? _lastTrackerMessage;

  bool get _supportsVotingAndBookmark => !widget.isSpoonacularSearchResult;

  @override
  void initState() {
    super.initState();
    _session = context.read<CookieRequest>();
    _recipeApi = RecipeApi(session: _session);
    _votingApi = VotingApi();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final recipe = widget.isSpoonacularSearchResult
          ? await _recipeApi.fetchSpoonacularDetail(
              widget.spoonacularId ?? widget.recipeId,
            )
          : await _recipeApi.fetchRecipeDetail(widget.recipeId);
      var cookingCount = 0;
      var votes = const VoteSummary(score: 0);
      var bookmarked = false;

      if (_supportsVotingAndBookmark) {
        try {
          votes = await _votingApi.fetchVoteSummary(widget.recipeId);
        } on VotingException {
          // Voting availability should not prevent reading recipe data.
        }
        if (AuthState.instance.isLoggedIn) {
          try {
            bookmarked = await _votingApi.isBookmarked(widget.recipeId);
          } on VotingException {
            // Server session, not a local flag, decides whether the action is allowed.
          }
        }
      }

      if (!widget.external) {
        try {
          final interaction = await _recipeApi.fetchInteractions(
            widget.recipeId,
          );
          cookingCount = (interaction['cooking_count'] as num?)?.toInt() ?? 0;
        } on DjangoApiException {
          // Recipe details remain usable if the interaction route is unavailable.
        }
      }

      if (!mounted) return;
      setState(() {
        _recipe = recipe;
        _votes = votes;
        _bookmarked = bookmarked;
        _cookingCount = cookingCount;
        _loading = false;
      });

      if (!widget.external && await _recipeApi.hasSession) {
        try {
          final interaction = await _recipeApi.recordView(widget.recipeId);
          if (!mounted) return;
          setState(() {
            _cookingCount =
                (interaction['cooking_count'] as num?)?.toInt() ??
                _cookingCount;
          });
        } on DjangoApiException {
          // A stale or expired session does not prevent public recipe reading.
        }
      }
    } on DjangoApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } on VotingException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Detail resep gagal dimuat. Silakan coba lagi.';
        _loading = false;
      });
    }
  }

  Future<void> _vote(int value) async {
    if (_voteBusy || !_supportsVotingAndBookmark) return;
    setState(() => _voteBusy = true);
    try {
      final summary = await _votingApi.vote(widget.recipeId, value);
      if (!mounted) return;
      setState(() => _votes = summary);
      if (summary.deleted) {
        _showMessage('Resep dihapus karena mencapai batas downvote.');
        Navigator.of(context).pop();
      }
    } on VotingException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
      if (error.requiresAuthentication) _requireLogin();
    } finally {
      if (mounted) setState(() => _voteBusy = false);
    }
  }

  Future<void> _toggleBookmark() async {
    if (_bookmarkBusy || !_supportsVotingAndBookmark) return;
    setState(() => _bookmarkBusy = true);
    try {
      final saved = await _votingApi.toggleBookmark(widget.recipeId);
      if (!mounted) return;
      setState(() => _bookmarked = saved);
      _showMessage(saved ? 'Resep disimpan ke bookmark.' : 'Bookmark dilepas.');
    } on VotingException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
      if (error.requiresAuthentication) _requireLogin();
    } finally {
      if (mounted) setState(() => _bookmarkBusy = false);
    }
  }

  Future<void> _completeCooking() async {
    if (!_confirmedCooking || _cookingBusy) {
      _showMessage('Centang konfirmasi setelah selesai memasak.');
      return;
    }
    if (!await _recipeApi.hasSession) {
      _showMessage('Masuk terlebih dahulu untuk mencatat masakan.');
      _requireLogin();
      return;
    }
    setState(() => _cookingBusy = true);
    try {
      final response = await _recipeApi.completeCooking(
        widget.external
            ? (widget.spoonacularId ?? widget.recipeId)
            : widget.recipeId,
        requestId: generateRequestId(),
        external: widget.external,
      );
      if (!mounted) return;
      setState(() {
        _cookingCount =
            (response['cooking_count'] as num?)?.toInt() ?? _cookingCount + 1;
        _confirmedCooking = false;
        _lastTrackerMessage = response['tracker_message']?.toString();
      });
      _showMessage('Riwayat memasak berhasil dicatat.');
    } on DjangoApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
      if (error.requiresAuthentication) _requireLogin();
    } finally {
      if (mounted) setState(() => _cookingBusy = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _requireLogin() {
    widget.onRequireLogin?.call();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _recipe;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Detail Resep'),
        foregroundColor: AppColors.green,
        backgroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _errorBody()
          : recipe == null
          ? _errorBody()
          : _detailBody(recipe),
    );
  }

  Widget _errorBody() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: AppColors.green,
          ),
          const SizedBox(height: 12),
          Text(
            _error ?? 'Detail resep tidak tersedia.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    ),
  );

  Widget _detailBody(Recipe recipe) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
    children: [
      _RecipeImage(url: recipe.imageUrl),
      const SizedBox(height: 18),
      Text(
        recipe.title,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(color: AppColors.green, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      Text(
        recipe.sourceName.isNotEmpty
            ? 'Sumber: ${recipe.sourceName}'
            : recipe.isExternal
            ? 'Sumber: Spoonacular'
            : 'Sumber: OlahRasa',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      if (!recipe.isExternal && !recipe.isPublished)
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text('Resep ini sudah tidak diterbitkan.'),
        ),
      if (_supportsVotingAndBookmark) ...[
        const SizedBox(height: 12),
        Row(
          children: [
            VotePill(
              summary: _votes,
              busy: _voteBusy,
              onUp: () => _vote(1),
              onDown: () => _vote(-1),
            ),
            const SizedBox(width: 12),
            BookmarkButton(
              saved: _bookmarked,
              busy: _bookmarkBusy,
              onPressed: _toggleBookmark,
            ),
          ],
        ),
      ],
      const SizedBox(height: 20),
      _section('Deskripsi', [
        Text(
          recipe.description.isNotEmpty
              ? recipe.description
              : 'Deskripsi belum tersedia.',
          style: const TextStyle(height: 1.45),
        ),
      ]),
      const SizedBox(height: 18),
      _section('Informasi resep', [
        _detailRow('Waktu persiapan', _minutes(recipe.preparationTime)),
        _detailRow('Waktu memasak', _minutes(recipe.cookingTime)),
        _detailRow(
          'Jumlah porsi',
          recipe.servings == null
              ? 'Belum tersedia'
              : '${recipe.servings} porsi',
        ),
      ]),
      const SizedBox(height: 18),
      _section('Informasi nutrisi', [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(_nutritionBasisLabel(recipe.nutritionBasis)),
        ),
        if (recipe.calories == null &&
            recipe.protein == null &&
            recipe.carbohydrates == null &&
            recipe.fat == null &&
            recipe.additionalNutrition.isEmpty)
          const Text('Informasi nutrisi belum tersedia.')
        else ...[
          if (recipe.calories != null)
            _detailRow('Kalori', _nutrient(recipe.calories, 'kcal')),
          if (recipe.protein != null)
            _detailRow('Protein', _nutrient(recipe.protein, 'g')),
          if (recipe.carbohydrates != null)
            _detailRow('Karbohidrat', _nutrient(recipe.carbohydrates, 'g')),
          if (recipe.fat != null)
            _detailRow('Lemak', _nutrient(recipe.fat, 'g')),
          for (final nutrient in recipe.additionalNutrition)
            _detailRow(nutrient.name, _nutrient(nutrient.value, nutrient.unit)),
        ],
      ]),
      const SizedBox(height: 18),
      _section('Bahan', [
        if (recipe.ingredients.isEmpty)
          const Text('Daftar bahan belum tersedia.')
        else
          for (final ingredient in recipe.ingredients)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  ', style: TextStyle(color: AppColors.green)),
                  Expanded(child: Text(ingredient.displayText)),
                ],
              ),
            ),
      ]),
      const SizedBox(height: 18),
      _section('Cara memasak', [
        if (recipe.instructions.isEmpty)
          const Text('Langkah memasak belum tersedia.')
        else
          for (var i = 0; i < recipe.instructions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: AppColors.green,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(recipe.instructions[i])),
                ],
              ),
            ),
      ]),
      const SizedBox(height: 22),
      _cookingPanel(),
    ],
  );

  Widget _cookingPanel() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFAF8),
      border: Border.all(color: const Color(0xFFF3D5CA)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _cookingCount > 0
              ? 'Sudah dicatat dimasak \$_cookingCount kali.'
              : 'Sudah mencoba resep ini?',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _confirmedCooking,
          onChanged: (value) =>
              setState(() => _confirmedCooking = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text(
            'Saya mengonfirmasi sudah memasak resep ini.',
            style: TextStyle(fontSize: 13),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _cookingBusy ? null : _completeCooking,
            icon: _cookingBusy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check),
            label: const Text('Catat selesai memasak'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.orange),
          ),
        ),
        if (_lastTrackerMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            _lastTrackerMessage!,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    ),
  );

  Widget _section(String title, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: VotingColors.greenDark,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 8),
      ...children,
    ],
  );

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _RecipeImage extends StatelessWidget {
  const _RecipeImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF0ED),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Center(
          child: Icon(Icons.restaurant_menu, size: 48, color: AppColors.green),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        url,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : Container(
                height: 220,
                color: const Color(0xFFEAF0ED),
                child: const Center(
                  child: Icon(
                    Icons.restaurant_menu,
                    size: 48,
                    color: AppColors.green,
                  ),
                ),
              ),
        errorBuilder: (_, _, _) => Container(
          height: 220,
          color: const Color(0xFFEAF0ED),
          child: const Center(
            child: Icon(
              Icons.restaurant_menu,
              size: 48,
              color: AppColors.green,
            ),
          ),
        ),
      ),
    );
  }
}

String _minutes(int? value) =>
    value == null ? 'Belum tersedia' : '$value menit';

String _nutrient(double? value, String unit) => value == null
    ? 'Belum tersedia'
    : '${value == value.truncateToDouble() ? value.toInt() : value.toStringAsFixed(1)}${unit.trim().isEmpty ? '' : ' $unit'}';

String _nutritionBasisLabel(String basis) {
  switch (basis) {
    case 'per_serving':
      return 'Nilai dasar per porsi.';
    case 'whole_recipe':
      return 'Nilai dasar untuk seluruh resep.';
    case 'mixed':
      return 'Basis nilai nutrisi berbeda-beda.';
    default:
      return 'Dasar perhitungan nutrisi belum diketahui; total tidak dihitung.';
  }
}
