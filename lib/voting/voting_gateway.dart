// lib/voting/voting_gateway.dart
//
// Antarmuka data modul Voting. Halaman hanya bergantung pada ini, jadi sumber data bisa
// ditukar (dummy sekarang, API Django nanti) tanpa mengubah UI.
import 'models/bookmark_filters.dart';
import 'models/bookmark_item.dart';
import 'models/vote_summary.dart';

/// Error yang pesannya boleh langsung ditampilkan ke pengguna.
class VotingException implements Exception {
  VotingException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  bool get requiresAuthentication =>
      statusCode == 401 ||
      (statusCode == 403 &&
          (message.toLowerCase().contains('credentials were not provided') ||
              message.toLowerCase().contains('login') ||
              message.toLowerCase().contains('silakan masuk')));

  @override
  String toString() => 'VotingException: $message';
}

abstract class VotingGateway {
  Future<BookmarkListResult> fetchBookmarks(
    BookmarkFilters filters, {
    int page = 1,
  });

  Future<void> clearBookmarks();

  /// [value] = 1 atau -1. Nilai yang sama menekan lagi = batal (aturan sama dengan Django).
  Future<VoteSummary> vote(int recipeId, int value);

  /// Mengembalikan true bila setelah toggle resep MASIH tersimpan.
  Future<bool> toggleBookmark(int recipeId);
}
