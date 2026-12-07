// lib/voting/models/bookmark_filters.dart

/// Filter halaman Bookmark; nama parameter sama dengan website.
class BookmarkFilters {
  const BookmarkFilters({
    this.query = '',
    this.sort = 'newest',
    this.source = '',
    this.vote = '',
    this.minScore = '',
  });

  final String query;

  /// newest | oldest | title
  final String sort;

  /// '' (semua) | community | api
  final String source;

  /// '' (semua) | up | down | none
  final String vote;

  /// Teks angka; kosong = tanpa filter.
  final String minScore;

  static const BookmarkFilters empty = BookmarkFilters();

  bool get isDefault =>
      query.isEmpty &&
      sort == 'newest' &&
      source.isEmpty &&
      vote.isEmpty &&
      minScore.isEmpty;

  BookmarkFilters copyWith({
    String? query,
    String? sort,
    String? source,
    String? vote,
    String? minScore,
  }) =>
      BookmarkFilters(
        query: query ?? this.query,
        sort: sort ?? this.sort,
        source: source ?? this.source,
        vote: vote ?? this.vote,
        minScore: minScore ?? this.minScore,
      );

  /// Query string untuk GET /api-voting/v1/bookmarks/ (parameter kosong dibuang).
  Map<String, String> toQuery({int page = 1}) {
    final trimmedQuery = query.trim();
    final score = int.tryParse(minScore.trim());
    return {
      if (trimmedQuery.isNotEmpty) 'q': trimmedQuery,
      'sort': sort,
      if (source.isNotEmpty) 'source': source,
      if (vote.isNotEmpty) 'vote': vote,
      if (score != null) 'min_score': '$score',
      if (page > 1) 'page': '$page',
    };
  }
}
