// lib/voting/dummy_voting_gateway.dart
//
// DATA TIRUAN (in-memory, hilang saat aplikasi ditutup). Perilakunya meniru aturan Django:
// vote sama = batal, vote berlawanan = ganti, filter q/sort/source/vote/min_score,
// 12 item per halaman. Diganti dengan gateway API saat backend dihubungkan.
import 'models/bookmark_filters.dart';
import 'models/bookmark_item.dart';
import 'models/vote_summary.dart';
import 'voting_gateway.dart';

class _Entry {
  _Entry({
    required this.id,
    required this.title,
    required this.savedAt,
    required this.source,
    required this.baseUp,
    required this.baseDown,
    this.userVote,
    this.preparation,
    this.cooking,
    this.servings,
    this.completed = false,
    this.viewed = false,
    this.published = true,
  });

  final int id;
  final String title;
  final DateTime savedAt;
  final String source;
  final int baseUp; // vote dari pengguna lain
  final int baseDown;
  int? userVote;
  final int? preparation;
  final int? cooking;
  final int? servings;
  final bool completed;
  final bool viewed;
  final bool published; // false -> kartu "Tidak tersedia" dan tidak bisa dibuka

  VoteSummary get summary {
    final up = baseUp + (userVote == 1 ? 1 : 0);
    final down = baseDown + (userVote == -1 ? 1 : 0);
    return VoteSummary(
      score: up - down,
      upvotes: up,
      downvotes: down,
      userVote: userVote,
    );
  }
}

class DummyVotingGateway implements VotingGateway {
  DummyVotingGateway({
    this.pageSize = 12,
    this.latency = const Duration(milliseconds: 350),
  }) : _entries = _seed();

  /// Satu instansi bersama supaya data bertahan saat berpindah tab.
  static final DummyVotingGateway shared = DummyVotingGateway();

  final int pageSize;
  final Duration latency;
  final List<_Entry> _entries;

  static List<_Entry> _seed() {
    // (judul, sumber, up, down, vote saya, hari lalu)
    const rows = <(String, String, int, int, int?, int)>[
      ('Sup Sayur', 'community', 0, 0, null, 0),
      ('Gado-Gado', 'community', 4, 1, 1, 1),
      ('Nasi Goreng Telur', 'api', 24, 2, null, 2),
      ('Soto Ayam', 'api', 9, 0, -1, 3),
      ('Tumis Kangkung', 'community', 2, 0, null, 4),
      ('Perkedel Kentang', 'community', 6, 3, 1, 5),
      ('Rawon', 'api', 15, 1, null, 6),
      ('Pecel Lele', 'community', 1, 2, null, 7),
      ('Capcay', 'api', 7, 0, null, 8),
      ('Ayam Bumbu Kuning', 'community', 12, 4, 1, 9),
      ('Bakwan Jagung', 'community', 3, 0, null, 10),
      ('Sayur Asem', 'api', 5, 1, null, 11),
      ('Telur Dadar Padang', 'community', 8, 0, 1, 12),
      ('Orek Tempe', 'community', 0, 1, -1, 13),
    ];
    final now = DateTime.now();
    return [
      for (var i = 0; i < rows.length; i++)
        _Entry(
          id: i + 1,
          title: rows[i].$1,
          source: rows[i].$2,
          baseUp: rows[i].$3,
          baseDown: rows[i].$4,
          userVote: rows[i].$5,
          savedAt: now.subtract(Duration(days: rows[i].$6, minutes: i)),
          // Variasi data supaya semua keadaan kartu terlihat (info kosong, status, tidak tersedia)
          preparation: i % 4 == 3 ? null : 5 + (i % 3) * 5,
          cooking: i % 4 == 2 ? null : 10 + (i % 4) * 5,
          servings: 2 + i % 3,
          completed: i % 5 == 0,
          viewed: i % 2 == 0 || i % 5 == 0,
          published: i != 13,
        ),
    ];
  }

  Future<void> _wait() => Future<void>.delayed(latency);

  BookmarkItem _toItem(_Entry e) => BookmarkItem(
    id: e.id,
    recipeId: e.id,
    title: e.title,
    savedAt: e.savedAt,
    source: e.source,
    imageUrl: '', // kosong -> kartu menampilkan placeholder foto seperti Figma
    votes: e.summary,
    preparationTime: e.preparation,
    cookingTime: e.cooking,
    servings: e.servings,
    completed: e.completed,
    viewed: e.viewed,
    isPublished: e.published,
  );

  @override
  Future<BookmarkListResult> fetchBookmarks(
    BookmarkFilters filters, {
    int page = 1,
  }) async {
    await _wait();
    final q = filters.query.trim().toLowerCase();
    final minScore = int.tryParse(filters.minScore.trim());

    final rows = _entries.where((e) {
      if (q.isNotEmpty && !e.title.toLowerCase().contains(q)) return false;
      if (filters.source.isNotEmpty && e.source != filters.source) return false;
      switch (filters.vote) {
        case 'up':
          if (e.userVote != 1) return false;
          break;
        case 'down':
          if (e.userVote != -1) return false;
          break;
        case 'none':
          if (e.userVote != null) return false;
          break;
        default:
          break;
      }
      if (minScore != null && e.summary.score < minScore) return false;
      return true;
    }).toList();

    switch (filters.sort) {
      case 'oldest':
        rows.sort((a, b) => a.savedAt.compareTo(b.savedAt));
        break;
      case 'title':
        rows.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      default:
        rows.sort((a, b) => b.savedAt.compareTo(a.savedAt));
        break;
    }

    final numPages = rows.isEmpty
        ? 1
        : (rows.length + pageSize - 1) ~/ pageSize;
    final current = page.clamp(1, numPages);
    final slice = rows
        .skip((current - 1) * pageSize)
        .take(pageSize)
        .map(_toItem)
        .toList();

    return BookmarkListResult(
      items: slice,
      pagination: PageInfo(
        page: current,
        numPages: numPages,
        hasPrevious: current > 1,
        hasNext: current < numPages,
      ),
      total: _entries.length,
      filteredCount: rows.length,
    );
  }

  _Entry _find(int id) {
    for (final e in _entries) {
      if (e.id == id) return e;
    }
    throw VotingException('Data tidak ditemukan.');
  }

  @override
  Future<VoteSummary> vote(int recipeId, int value) async {
    await _wait();
    if (value != 1 && value != -1) {
      throw VotingException('Nilai vote tidak valid.');
    }
    final e = _find(recipeId);
    e.userVote = e.userVote == value ? null : value;
    return e.summary;
  }

  @override
  Future<bool> toggleBookmark(int recipeId) async {
    await _wait();
    final e = _find(recipeId);
    _entries.remove(
      e,
    ); // halaman ini hanya berisi resep tersimpan -> toggle = lepas
    return false;
  }

  @override
  Future<void> clearBookmarks() async {
    await _wait();
    _entries.clear();
  }
}
