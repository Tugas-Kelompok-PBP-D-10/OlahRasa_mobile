// lib/voting/widgets/vote_pill.dart
import 'package:flutter/material.dart';

import '../models/vote_summary.dart';
import '../voting_colors.dart';
import 'vote_icons.dart';

/// Pil vote: [panah atas] skor [panah bawah]. Tiga keadaan sesuai Figma:
/// belum vote (garis hitam), upvote (oranye), downvote (hijau).
class VotePill extends StatelessWidget {
  const VotePill({
    super.key,
    required this.summary,
    required this.onUp,
    required this.onDown,
    this.busy = false,
  });

  final VoteSummary summary;
  final VoidCallback onUp;
  final VoidCallback onDown;

  /// Selama true, ketukan diabaikan (mencegah vote ganda saat request berjalan).
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final Color background = summary.isUp
        ? VotingColors.up
        : summary.isDown
            ? VotingColors.down
            : Colors.transparent;
    final Color border = summary.isUp
        ? VotingColors.up
        : summary.isDown
            ? VotingColors.down
            : VotingColors.ink;
    final Color foreground =
        (summary.isUp || summary.isDown) ? Colors.white : VotingColors.ink;

    return Opacity(
      opacity: busy ? 0.6 : 1,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border, width: 1.5),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _VoteButton(
              label: 'Upvote',
              pressed: summary.isUp,
              onTap: busy ? null : onUp,
              child: VoteIcon(
                kind: VoteIconKind.up,
                color: foreground,
                filled: summary.isUp,
              ),
            ),
            SizedBox(
              width: 30,
              child: Text(
                '${summary.score}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: foreground,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _VoteButton(
              label: 'Downvote',
              pressed: summary.isDown,
              onTap: busy ? null : onDown,
              child: VoteIcon(
                kind: VoteIconKind.down,
                color: foreground,
                filled: summary.isDown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({
    required this.label,
    required this.pressed,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool pressed;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: pressed,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 20,
        child: SizedBox(width: 32, height: 32, child: Center(child: child)),
      ),
    );
  }
}
