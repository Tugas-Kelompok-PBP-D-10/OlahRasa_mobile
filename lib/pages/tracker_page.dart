import 'package:flutter/material.dart';
import '../services/tracker_api.dart';
import '../models/tracker_dashboard.dart';
import '../widgets/tracker/weekly_activity_card.dart';
import '../widgets/tracker/nutrition_progress_card.dart';
import '../models/nutrition_target.dart';
import '../models/cooking_history.dart';
import '../widgets/tracker/cooking_history_card.dart';
import '../widgets/tracker/achievement_card.dart';
import 'package:provider/provider.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../voting/api_voting_gateway.dart';
import '../voting/models/bookmark_filters.dart';
import '../voting/models/bookmark_item.dart';

import '../widgets/tracker/bookmarked_recipes_card.dart';
import 'recipe_detail_page.dart';
import 'package:http/http.dart' as http;
import '../services/auth_state.dart';

class TrackerPage extends StatelessWidget {
  const TrackerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthState.instance;

    return ListenableBuilder(
      listenable: auth,
      builder: (context, child) {
        if (!auth.isLoggedIn) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Login Required',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Silakan login melalui menu Account '
                    'untuk mengakses Tracker.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return _TrackerContent(
          key: ValueKey(auth.token),
        );
      },
    );
  }
}

class _TrackerContent extends StatefulWidget {
  const _TrackerContent({super.key});

  @override
  State<_TrackerContent> createState() =>
      _TrackerPageState();
}


class _TrackerPageState extends State<_TrackerContent> {
  final _formKey = GlobalKey<FormState>();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  late final http.Client _client;
  late final TrackerApi _api;
  late Future<TrackerDashboard> _dashboardFuture;
  late Future<List<CookingHistory>> _historyFuture;
  late final ApiVotingGateway _votingApi;
  late Future<BookmarkListResult> _bookmarkFuture;

  int? _savedProtein, _savedCarbs, _savedFat;

  bool get _hasTarget => _savedProtein != null;

  bool _isLoadingTarget = true;
  bool _isSaving = false;
  bool _isEditing = false;
  String? _targetError;

 @override
void dispose() {
  _client.close();

  _protein.dispose();
  _carbs.dispose();
  _fat.dispose();

  super.dispose();
}

void _reloadBookmarks() {
  setState(() {
    _bookmarkFuture = _votingApi.fetchBookmarks(
      BookmarkFilters.empty,
    );
  });
}

Future<void> _openBookmarkedRecipe(
  BookmarkItem item,
) async {
  await openRecipeDetail(context, item);

  if (!mounted) return;

  setState(() {
    _bookmarkFuture = _votingApi.fetchBookmarks(
      BookmarkFilters.empty,
    );

    _dashboardFuture = _api.fetchDashboard();

    _historyFuture = _api.fetchHistory();
  });
}
  String? _validate(String? v) {
    final n = int.tryParse((v ?? '').trim());
    if (n == null) return 'Isi dengan angka';
    if (n < 1 || n > 10000) return 'Harus antara 1 - 10.000';
    return null;
  }


Future<void> _loadNutritionTarget() async {
  setState(() {
    _isLoadingTarget = true;
    _targetError = null;
  });

  try {
    final NutritionTarget? target =
        await _api.fetchNutritionTarget();

    if (!mounted) return;

    setState(() {
      _savedProtein = target?.proteinG;
      _savedCarbs = target?.carbsG;
      _savedFat = target?.fatG;
      _isEditing = false;
    });
  } catch (e) {
    if (!mounted) return;

    setState(() {
      _targetError = e.toString();
    });
  } finally {
    if (mounted) {
      setState(() {
        _isLoadingTarget = false;
      });
    }
  }
}


 
 Future<void> _save() async {
  if (_isSaving) return;

  if (!_formKey.currentState!.validate()) return;

  final protein = int.parse(_protein.text.trim());
  final carbs = int.parse(_carbs.text.trim());
  final fat = int.parse(_fat.text.trim());

  FocusScope.of(context).unfocus();

  setState(() {
    _isSaving = true;
  });

  try {
    final target = await _api.saveNutritionTarget(
      protein: protein,
      carbs: carbs,
      fat: fat,
    );

    if (!mounted) return;

    setState(() {
      _savedProtein = target.proteinG;
      _savedCarbs = target.carbsG;
      _savedFat = target.fatG;

      _isEditing = false;

      // Refresh Nutrition Progress
      _dashboardFuture = _api.fetchDashboard();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Target nutrisi berhasil disimpan'),
      ),
    );

  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal menyimpan target: $e'),
      ),
    );

  } finally {
    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }
}


void _edit() {
  _protein.text = '${_savedProtein ?? ''}';
  _carbs.text = '${_savedCarbs ?? ''}';
  _fat.text = '${_savedFat ?? ''}';

  setState(() {
    _isEditing = true;
  });
}

void _cancelEdit() {
  setState(() {
    _isEditing = false;
  });
}


Future<void> _delete() async {
  if (_isSaving) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Hapus Nutrition Target?'),
        content: const Text(
          'Target nutrisi mingguanmu akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('Hapus'),
          ),
        ],
      );
    },
  );

  if (!mounted || confirmed != true) return;

  setState(() {
    _isSaving = true;
  });

  try {
    await _api.deleteNutritionTarget();

    if (!mounted) return;

    setState(() {
      _savedProtein = null;
      _savedCarbs = null;
      _savedFat = null;

      _protein.clear();
      _carbs.clear();
      _fat.clear();

      _isEditing = false;

      // Refresh Nutrition Progress
      _dashboardFuture = _api.fetchDashboard();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Target nutrisi berhasil dihapus'),
      ),
    );

  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal menghapus target: $e'),
      ),
    );

  } finally {
    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }
}


  Widget _field(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          enabled: !_isSaving,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: label,
            suffixText: 'g',
            border: const OutlineInputBorder(),
          ),
          validator: _validate,
        ),
      );


 Widget _buildGreeting() {
  final username =
      AuthState.instance.profile?['username']?.toString()
      ?? 'User';

  return Row(
    children: [
      const CircleAvatar(
        radius: 42,
        backgroundColor: Color(0xFFE5E5E5),
        child: Icon(
          Icons.person,
          size: 40,
          color: Colors.grey,
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, $username!',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE87949),
              ),
            ),
            const Text(
              "Let's see your weekly progress",
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFFE87949),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}


Widget _buildCookingHistory() {
  return FutureBuilder<List<CookingHistory>>(
    future: _historyFuture,

    builder: (context, snapshot) {

      // LOADING
      if (snapshot.connectionState ==
          ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      // ERROR
      if (snapshot.hasError) {
        return Column(
          children: [
            const Text(
              'Gagal memuat riwayat memasak',
            ),

            TextButton(
              onPressed: () {
                setState(() {
                  _historyFuture = _api.fetchHistory();
                });
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        );
      }

      // DATA
      final history = snapshot.data ?? [];

      return CookingHistoryCard(
        history: history,
      );
    },
  );
}


Widget _buildBookmarkedRecipes() {
  return FutureBuilder<BookmarkListResult>(
    future: _bookmarkFuture,
    builder: (context, snapshot) {

      // LOADING
      if (snapshot.connectionState ==
          ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      // ERROR
      if (snapshot.hasError) {
        return Column(
          children: [
            const Text(
              'Gagal memuat bookmark',
            ),
            TextButton(
              onPressed: _reloadBookmarks,
              child: const Text('Coba Lagi'),
            ),
          ],
        );
      }

      // EMPTY RESPONSE
      if (!snapshot.hasData) {
        return const Center(
          child: Text('Tidak ada data bookmark'),
        );
      }

      // DATA
      final bookmarks = snapshot.data!;

      return BookmarkedRecipesCard(
        items: bookmarks.items,
        total: bookmarks.total,
        onOpen: _openBookmarkedRecipe,
      );
    },
  );
}



Widget _buildCookingStreak(CookingStreak streak) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department,
            color: Colors.orange,
            size: 48,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Cooking Streak'),
                Text(
                  '${streak.current} hari',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Longest streak: ${streak.longest} hari',
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}



Widget _buildDashboard() {
  return FutureBuilder<TrackerDashboard>(
    future: _dashboardFuture,
    builder: (context, snapshot) {
      // LOADING
      if (snapshot.connectionState ==
          ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      // ERROR
      if (snapshot.hasError) {
        return Column(
          children: [
            Text('Error: ${snapshot.error}'),
            TextButton(
              onPressed: () {
                setState(() {
                  _dashboardFuture =
                      _api.fetchDashboard();
                });
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        );
      }

      // EMPTY
      if (!snapshot.hasData) {
        return const Center(
          child: Text('Tidak ada data'),
        );
      }

      // DATA
      final dashboard = snapshot.data!;

     

return Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    _buildCookingStreak(dashboard.streak),

    const SizedBox(height: 16),

    WeeklyActivityCard(
      week: dashboard.week,
    ),

    const SizedBox(height: 24),

    NutritionProgressCard(
      nutrients: dashboard.nutrients,
    ),

    const SizedBox(height: 24),

    // NUTRITION TARGET
    Text(
      'Nutrition Target',
      style: Theme.of(context).textTheme.titleLarge,
    ),

    const SizedBox(height: 8),

    Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _buildNutritionTarget(),
      ),
    ),

    const SizedBox(height: 24),

    // ACHIEVEMENTS
    AchievementCard(
      badges: dashboard.badges,
      badgesEarned: dashboard.badgesEarned,
    ),
  ],
);

    },
  );
}


 
@override
Widget build(BuildContext context) {
  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _buildGreeting(),

      const SizedBox(height: 24),

      _buildDashboard(),

      const SizedBox(height: 24),

      _buildCookingHistory(),

      // NEW: BOOKMARKED RECIPES
      const SizedBox(height: 24),

      _buildBookmarkedRecipes(),
    ],
  );
}



Widget _buildNutritionTarget() {
  if (_isLoadingTarget) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  if (_targetError != null) {
    return Column(
      children: [
        Text(_targetError!),
        TextButton(
          onPressed: _loadNutritionTarget,
          child: const Text('Coba Lagi'),
        ),
      ],
    );
  }

  if (_hasTarget && !_isEditing) {
    return _buildSaved(context);
  }

  return _buildForm();
}


  Widget _buildForm() {
  return Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Atur target nutrisi mingguanmu (1 - 10.000 g).',
        ),

        const SizedBox(height: 16),

        _field('Protein', _protein),
        _field('Carbs', _carbs),
        _field('Fat', _fat),

        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    _isEditing
                        ? 'Simpan Perubahan'
                        : 'Simpan Target',
                  ),
          ),
        ),

        if (_isEditing)
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: _isSaving ? null : _cancelEdit,
              child: const Text('Batal'),
            ),
          ),
      ],
    ),
  );
}


  Widget _buildSaved(BuildContext context) {
    Widget item(String label, int value) => Expanded(
          child: Column(
            children: [
              Text('$value g',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        );
    return Column(
      children: [
        Row(children: [
          item('Protein', _savedProtein!),
          item('Carbs', _savedCarbs!),
          item('Fat', _savedFat!),
        ]),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.icon(
             onPressed: _isSaving ? null : _edit,
              icon: const Icon(Icons.edit),
              label: const Text('Ubah'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: _isSaving ? null : _delete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Hapus'),
            ),
          ],
        ),
      ],
    );
  }

@override
void initState() {
  super.initState();

  _client = http.Client();

  _api = TrackerApi(client: _client);

  _votingApi = ApiVotingGateway(
    session: context.read<CookieRequest>(),
  );

  _dashboardFuture = _api.fetchDashboard();

  _historyFuture = _api.fetchHistory();

  _bookmarkFuture = _votingApi.fetchBookmarks(
    BookmarkFilters.empty,
  );

  _loadNutritionTarget();
}


}
