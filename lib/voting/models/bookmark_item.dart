// lib/voting/models/bookmark_item.dart
import 'vote_summary.dart';

/// Satu kartu pada halaman Bookmark (elemen `results` dari /api-voting/v1/bookmarks/).
class BookmarkItem {
  const BookmarkItem({
    required this.id,
    required this.recipeId,
    required this.title,
    required this.savedAt,
    required this.source,
    required this.imageUrl,
    required this.votes,
    this.preparationTime,
    this.cookingTime,
    this.servings,
    this.isPublished = true,
    this.viewed = false,
    this.completed = false,
  });

  final int id;
  final int recipeId;
  final String title;
  final DateTime? savedAt;

  /// 'community' atau 'api'.
  final String source;
  final String imageUrl;
  final int? preparationTime;
  final int? cookingTime;
  final int? servings;
  final bool isPublished;
  final VoteSummary votes;
  final bool viewed;
  final bool completed;

  bool get isCommunity => source == 'community';

  BookmarkItem withVotes(VoteSummary next) => BookmarkItem(
        id: id,
        recipeId: recipeId,
        title: title,
        savedAt: savedAt,
        source: source,
        imageUrl: imageUrl,
        votes: next,
        preparationTime: preparationTime,
        cookingTime: cookingTime,
        servings: servings,
        isPublished: isPublished,
        viewed: viewed,
        completed: completed,
      );

  factory BookmarkItem.fromJson(Map<String, dynamic> json) {
    int? optInt(Object? v) => v is num ? v.toInt() : null;
    final votes = json['votes'];
    return BookmarkItem(
      id: optInt(json['id']) ?? 0,
      recipeId: optInt(json['recipe_id']) ?? 0,
      title: (json['title'] as String?) ?? '',
      savedAt: DateTime.tryParse((json['saved_at'] as String?) ?? ''),
      source: (json['source'] as String?) ?? 'api',
      imageUrl: (json['image_url'] as String?) ?? '',
      preparationTime: optInt(json['preparation_time']),
      cookingTime: optInt(json['cooking_time']),
      servings: optInt(json['servings']),
      isPublished: json['is_published'] != false,
      votes: votes is Map<String, dynamic>
          ? VoteSummary.fromJson(votes)
          : const VoteSummary(score: 0),
      viewed: json['viewed'] == true,
      completed: json['completed'] == true,
    );
  }
}

class PageInfo {
  const PageInfo({
    this.page = 1,
    this.numPages = 1,
    this.hasPrevious = false,
    this.hasNext = false,
  });

  final int page;
  final int numPages;
  final bool hasPrevious;
  final bool hasNext;

  factory PageInfo.fromJson(Map<String, dynamic> json) => PageInfo(
        page: (json['page'] as num?)?.toInt() ?? 1,
        numPages: (json['num_pages'] as num?)?.toInt() ?? 1,
        hasPrevious: json['has_previous'] == true,
        hasNext: json['has_next'] == true,
      );
}

/// Seluruh respons daftar bookmark.
class BookmarkListResult {
  const BookmarkListResult({
    required this.items,
    required this.pagination,
    required this.total,
    required this.filteredCount,
  });

  final List<BookmarkItem> items;
  final PageInfo pagination;

  /// Seluruh bookmark milik user (angka pada badge kuning).
  final int total;

  /// Jumlah setelah filter diterapkan.
  final int filteredCount;

  factory BookmarkListResult.fromJson(Map<String, dynamic> json) {
    final rawItems = json['results'];
    final pagination = json['pagination'];
    return BookmarkListResult(
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(BookmarkItem.fromJson)
              .toList()
          : const [],
      pagination: pagination is Map<String, dynamic>
          ? PageInfo.fromJson(pagination)
          : const PageInfo(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      filteredCount: (json['filtered_count'] as num?)?.toInt() ?? 0,
    );
  }
}
