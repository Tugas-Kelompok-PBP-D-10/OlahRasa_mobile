// lib/voting/widgets/bookmark_card.dart
import 'package:flutter/material.dart';

import '../format.dart';
import '../models/bookmark_item.dart';
import '../voting_colors.dart';
import 'bookmark_button.dart';
import 'vote_pill.dart';

/// Kartu satu bookmark, susunan mengikuti Figma "Mobile / Bookmark":
/// foto (badge sumber di kiri atas) -> judul -> "Disimpan ..." -> [vote pill] ... [bookmark].
class BookmarkCard extends StatelessWidget {
  const BookmarkCard({
    super.key,
    required this.item,
    required this.onVote,
    required this.onRemoveBookmark,
    this.voteBusy = false,
    this.bookmarkBusy = false,
  });

  final BookmarkItem item;

  /// Dipanggil dengan 1 (upvote) atau -1 (downvote).
  final void Function(int value) onVote;
  final VoidCallback onRemoveBookmark;
  final bool voteBusy;
  final bool bookmarkBusy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: VotingColors.white,
        border: Border.all(color: VotingColors.line),
        borderRadius: BorderRadius.circular(VotingColors.radiusLg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D03695E),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Photo(item: item),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: VotingColors.greenDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  savedLabel(item.savedAt),
                  style: const TextStyle(
                    color: VotingColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    VotePill(
                      summary: item.votes,
                      busy: voteBusy,
                      onUp: () => onVote(1),
                      onDown: () => onVote(-1),
                    ),
                    // Halaman ini hanya berisi resep yang sudah disimpan, jadi selalu "saved".
                    BookmarkButton(
                      saved: true,
                      busy: bookmarkBusy,
                      onPressed: onRemoveBookmark,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.item});

  final BookmarkItem item;

  @override
  Widget build(BuildContext context) {
    final Widget placeholder = Container(
      color: VotingColors.imageBg,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Text(
        'Placeholder foto makanan (${item.title})',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: VotingColors.muted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (item.imageUrl.isEmpty)
            placeholder
          else
            Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => placeholder,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
            ),
          Positioned(
            left: 10,
            top: 10,
            right: 10,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _Badge(item.isCommunity ? 'Resep komunitas' : 'Resep API'),
                if (!item.isPublished) const _Badge('Tidak tersedia'),
                if (item.completed) const _Badge('✓ Sudah dimasak'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: VotingColors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: VotingColors.text,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
