// lib/voting/models/vote_summary.dart

/// Ringkasan vote satu resep (respons /api-voting/v1/recipes/<id>/vote/).
class VoteSummary {
  const VoteSummary({
    required this.score,
    this.upvotes = 0,
    this.downvotes = 0,
    this.userVote,
    this.deleted = false,
  });

  final int score;
  final int upvotes;
  final int downvotes;

  /// 1 = saya upvote, -1 = saya downvote, null = belum vote.
  final int? userVote;

  /// true bila resep terhapus otomatis (mencapai 100 downvote).
  final bool deleted;

  bool get isUp => userVote == 1;
  bool get isDown => userVote == -1;

  factory VoteSummary.fromJson(Map<String, dynamic> json) {
    int asInt(Object? v) => v is num ? v.toInt() : 0;
    final uv = json['user_vote'];
    return VoteSummary(
      score: asInt(json['score']),
      upvotes: asInt(json['upvotes']),
      downvotes: asInt(json['downvotes']),
      userVote: uv is num ? uv.toInt() : null,
      deleted: json['deleted'] == true,
    );
  }
}
