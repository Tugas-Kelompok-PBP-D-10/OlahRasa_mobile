// tool/dummy_check.dart  ->  dart run tool/dummy_check.dart
import '../lib/voting/dummy_voting_gateway.dart';
import '../lib/voting/models/bookmark_filters.dart';

int failed = 0;
void check(String name, Object? actual, Object? expected) {
  final ok = actual.toString() == expected.toString();
  if (!ok) failed++;
  print('${ok ? "PASS" : "FAIL"}  $name${ok ? "" : "  -> $actual (harus $expected)"}');
}

Future<void> main() async {
  final g = DummyVotingGateway(latency: Duration.zero);

  var r = await g.fetchBookmarks(BookmarkFilters.empty);
  check('total', r.total, 14);
  check('halaman 1 berisi 12', r.items.length, 12);
  check('numPages', r.pagination.numPages, 2);
  check('terbaru dulu', r.items.first.title, 'Sup Sayur');
  r = await g.fetchBookmarks(BookmarkFilters.empty, page: 2);
  check('halaman 2 berisi 2', r.items.length, 2);
  r = await g.fetchBookmarks(BookmarkFilters.empty, page: 99);
  check('halaman kelebihan -> terakhir', r.pagination.page, 2);

  r = await g.fetchBookmarks(const BookmarkFilters(source: 'api'));
  check('filter api', r.items.map((e) => e.title).toList(),
      ['Nasi Goreng Telur', 'Soto Ayam', 'Rawon', 'Capcay', 'Sayur Asem']);
  r = await g.fetchBookmarks(const BookmarkFilters(vote: 'down'));
  check('filter vote down', r.items.map((e) => e.title).toList(), ['Soto Ayam', 'Orek Tempe']);
  r = await g.fetchBookmarks(const BookmarkFilters(query: 'GADO'));
  check('cari (tak peka huruf)', r.items.length, 1);
  r = await g.fetchBookmarks(const BookmarkFilters(minScore: '20'));
  check('skor minimal 20', r.items.map((e) => e.title).toList(), ['Nasi Goreng Telur']);
  r = await g.fetchBookmarks(const BookmarkFilters(sort: 'title'));
  check('urut judul', r.items.first.title, 'Ayam Bumbu Kuning');
  r = await g.fetchBookmarks(const BookmarkFilters(query: 'tidakada'));
  check('kosong: filtered 0, total tetap', [r.filteredCount, r.total], [0, 14]);

  var v = await g.vote(1, 1); // Sup Sayur 0/0, belum vote
  check('upvote', [v.score, v.userVote], [1, 1]);
  v = await g.vote(1, 1);
  check('upvote lagi = batal', [v.score, v.userVote], [0, null]);
  v = await g.vote(1, -1);
  check('downvote', [v.score, v.userVote], [-1, -1]);
  v = await g.vote(1, 1);
  check('ganti ke upvote', [v.score, v.userVote], [1, 1]);

  try {
    await g.vote(999, 1);
    check('id tak ada', 'tidak error', 'error');
  } catch (e) {
    check('id tak ada -> error', e.toString().contains('tidak ditemukan'), true);
  }

  await g.toggleBookmark(2);
  r = await g.fetchBookmarks(BookmarkFilters.empty);
  check('lepas bookmark', [r.total, r.items.any((e) => e.id == 2)], [13, false]);
  await g.clearBookmarks();
  r = await g.fetchBookmarks(BookmarkFilters.empty);
  check('hapus semua', r.total, 0);

  print(failed == 0 ? '\nSEMUA LULUS' : '\n$failed GAGAL');
  if (failed != 0) throw StateError('gagal');
}
