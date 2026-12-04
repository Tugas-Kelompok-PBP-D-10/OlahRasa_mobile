// lib/voting/widgets/bookmark_button.dart
import 'package:flutter/material.dart';

import '../voting_colors.dart';
import 'vote_icons.dart';

/// Tombol bulat bookmark: kosong (belum disimpan) atau kuning (sudah disimpan).
class BookmarkButton extends StatelessWidget {
  const BookmarkButton({
    super.key,
    required this.saved,
    required this.onPressed,
    this.busy = false,
  });

  final bool saved;
  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: busy ? 0.6 : 1,
      child: Semantics(
        button: true,
        selected: saved,
        label: saved ? 'Lepas bookmark' : 'Simpan resep',
        child: InkResponse(
          onTap: busy ? null : onPressed,
          radius: 28,
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: saved ? VotingColors.saved : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: VotingColors.ink, width: 1.5),
            ),
            child: const VoteIcon(
              kind: VoteIconKind.bookmark,
              color: VotingColors.ink,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
