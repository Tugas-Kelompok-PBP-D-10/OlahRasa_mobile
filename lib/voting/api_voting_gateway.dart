import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../config/api_config.dart';
import '../services/django_api_client.dart';
import 'models/bookmark_filters.dart';
import 'models/bookmark_item.dart';
import 'models/vote_summary.dart';
import 'voting_gateway.dart';

class ApiVotingGateway implements VotingGateway {
  ApiVotingGateway({required CookieRequest session})
    : _client = DjangoApiClient(session: session);

  final DjangoApiClient _client;

  @override
  Future<BookmarkListResult> fetchBookmarks(
    BookmarkFilters filters, {
    int page = 1,
  }) async {
    try {
      final response = await _client.getJson(
        ApiConfig.votingBookmarks,
        queryParameters: filters.toQuery(page: page),
      );
      if (response is! Map) {
        throw VotingException(
          'Format daftar bookmark dari server tidak sesuai.',
        );
      }
      return BookmarkListResult.fromJson(Map<String, dynamic>.from(response));
    } on DjangoApiException catch (error) {
      throw VotingException(error.message, statusCode: error.statusCode);
    } catch (error) {
      throw VotingException('Gagal memuat bookmark: $error');
    }
  }

  @override
  Future<void> clearBookmarks() async {
    try {
      await _client.delete(ApiConfig.votingBookmarks);
    } on DjangoApiException catch (error) {
      throw VotingException(error.message, statusCode: error.statusCode);
    } catch (error) {
      throw VotingException('Gagal menghapus bookmark: $error');
    }
  }

  @override
  Future<VoteSummary> vote(int recipeId, int value) async {
    try {
      final response = await _client.postJson(ApiConfig.recipeVote(recipeId), {
        'value': value,
      });
      if (response is! Map) {
        throw VotingException(
          'Format ringkasan vote dari server tidak sesuai.',
        );
      }
      return VoteSummary.fromJson(Map<String, dynamic>.from(response));
    } on DjangoApiException catch (error) {
      throw VotingException(error.message, statusCode: error.statusCode);
    } catch (error) {
      throw VotingException('Vote gagal dikirim: $error');
    }
  }

  @override
  Future<bool> toggleBookmark(int recipeId) async {
    try {
      final response = await _client.postJson(
        ApiConfig.recipeBookmark(recipeId),
        const {},
      );
      if (response is! Map || response['bookmarked'] is! bool) {
        throw VotingException('Status bookmark dari server tidak sesuai.');
      }
      return response['bookmarked'] as bool;
    } on DjangoApiException catch (error) {
      throw VotingException(error.message, statusCode: error.statusCode);
    } catch (error) {
      throw VotingException('Bookmark gagal diperbarui: $error');
    }
  }

  Future<VoteSummary> fetchVoteSummary(int recipeId) async {
    try {
      final response = await _client.getJson(ApiConfig.recipeVote(recipeId));
      if (response is! Map) {
        throw VotingException(
          'Format ringkasan vote dari server tidak sesuai.',
        );
      }
      return VoteSummary.fromJson(Map<String, dynamic>.from(response));
    } on DjangoApiException catch (error) {
      throw VotingException(error.message, statusCode: error.statusCode);
    } catch (error) {
      throw VotingException('Gagal memuat vote: $error');
    }
  }

  Future<bool> isBookmarked(int recipeId) async {
    var page = 1;
    while (true) {
      final result = await fetchBookmarks(BookmarkFilters.empty, page: page);
      if (result.items.any((item) => item.recipeId == recipeId)) return true;
      if (!result.pagination.hasNext) return false;
      page += 1;
    }
  }
}
