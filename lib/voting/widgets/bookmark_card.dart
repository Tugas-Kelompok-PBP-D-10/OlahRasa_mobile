// lib/voting/widgets/bookmark_card.dart
import 'package:flutter/material.dart';

import '../format.dart';
import '../models/bookmark_item.dart';
import '../voting_colors.dart';
import 'bookmark_button.dart';
import 'vote_pill.dart';

/// Kartu satu bookmark, mengikuti kartu resep di website (recipe-card + recipe-theme.css):
///   foto 180 -> [badge sumber] -> judul -> info waktu/porsi -> status Dilihat/Sudah dimasak
///   -> "Disimpan ..." -> garis -> [vote pill] ........ [bookmark].
/// Seluruh bagian atas garis bisa diketuk ([onOpen]) untuk membuka detail resep;
/// baris vote/bookmark tidak ikut membuka detail.
class BookmarkCard extends StatelessWidget {
  const BookmarkCard({
    super.key,
    required this.item,
    required this.onVote,
    required this.onRemoveBookmark,
    this.onOpen,
    this.voteBusy = false,
    this.bookmarkBusy = false,
  });

  final BookmarkItem item;

  /// Dipanggil dengan 1 (upvote) atau -1 (downvote).
  final void Function(int value) onVote;
  final VoidCallback onRemoveBookmark;

  /// null = kartu tidak bisa dibuka (resep sudah tidak dipublikasikan, sama seperti website).
  final VoidCallback? onOpen;
  final bool voteBusy;
  final bool bookmarkBusy;

  @override
  Widget build(BuildContext context) {
    final info = recipeInfoLine(
      preparation: item.preparationTime,
      cooking: item.cookingTime,
      servings: item.servings,
    );

    final Widget content = Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              _Badge(
                item.isCommunity ? 'Resep komunitas' : 'Resep API',
                background: VotingColors.greenDark,
                foreground: VotingColors.white,
              ),
              if (!item.isPublished)
                const _Badge(
                  'Tidak tersedia',
                  background: VotingColors.softBg,
                  foreground: VotingColors.muted,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: const TextStyle(
              color: VotingColors.greenDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.16,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          if (info.isNotEmpty) ...[
            Text(
              info,
              style: const TextStyle(
                color: VotingColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
          ] else
            const SizedBox(height: 6),
          if (item.viewed)
            const _StatusChip(
              '✓ Dilihat',
              background: VotingColors.greenTint,
              foreground: VotingColors.greenDark,
            ),
          if (item.completed)
            const _StatusChip(
              '✓ Sudah dimasak',
              background: VotingColors.orangeTint,
              foreground: VotingColors.danger,
            ),
          Text(
            savedLabel(item.savedAt),
            style: const TextStyle(
              color: VotingColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    final bool openable = onOpen != null;
    final Widget tappableArea = Opacity(
      opacity: openable ? 1 : 0.6,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Photo(item: item),
              content,
            ],
          ),
        ),
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: VotingColors.white,
        border: Border.all(color: VotingColors.line),
        borderRadius: BorderRadius.circular(VotingColors.radiusLg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D03695E), // 0 6px 20px rgba(3,105,94,.05)
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          openable
              ? tappableArea
              : Tooltip(
                  message: 'Resep ini sudah tidak ditampilkan di katalog',
                  child: tappableArea,
                ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: VotingColors.line)),
            ),
            child: Row(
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
    const placeholder = Center(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'Foto belum tersedia',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: VotingColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );

    return Container(
      height: 180,
      width: double.infinity,
      color: VotingColors.softBg,
      child: item.imageUrl.isEmpty
          ? placeholder
          : Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (context, error, stack) => placeholder,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
            ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, {required this.background, required this.foreground});

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// "✓ Dilihat" / "✓ Sudah dimasak": satu baris sendiri, lebar sebatas isi, jarak bawah 6.
class _StatusChip extends StatelessWidget {
  const _StatusChip(
    this.text, {
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: foreground,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
