// lib/voting/widgets/vote_icons.dart
//
// Ikon vote & bookmark digambar ulang dari path SVG di website
// (voting/_recipe_actions.html, viewBox 24x24), jadi bentuknya sama dengan Figma/website.
import 'package:flutter/material.dart';

enum VoteIconKind { up, down, bookmark }

class VoteIcon extends StatelessWidget {
  const VoteIcon({
    super.key,
    required this.kind,
    required this.color,
    this.filled = false,
    this.size = 18,
  });

  final VoteIconKind kind;
  final Color color;
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _VoteIconPainter(kind: kind, color: color, filled: filled),
    );
  }
}

class _VoteIconPainter extends CustomPainter {
  _VoteIconPainter({
    required this.kind,
    required this.color,
    required this.filled,
  });

  final VoteIconKind kind;
  final Color color;
  final bool filled;

  Path _path() {
    final p = Path();
    switch (kind) {
      case VoteIconKind.up: // M9 18v-6H5l7-7 7 7h-4v6H9z
        p
          ..moveTo(9, 18)
          ..lineTo(9, 12)
          ..lineTo(5, 12)
          ..lineTo(12, 5)
          ..lineTo(19, 12)
          ..lineTo(15, 12)
          ..lineTo(15, 18)
          ..close();
      case VoteIconKind.down: // M15 6v6h4l-7 7-7-7h4V6h6z
        p
          ..moveTo(15, 6)
          ..lineTo(15, 12)
          ..lineTo(19, 12)
          ..lineTo(12, 19)
          ..lineTo(5, 12)
          ..lineTo(9, 12)
          ..lineTo(9, 6)
          ..close();
      case VoteIconKind
          .bookmark: // m19 21-7-4-7 4V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v16z
        p
          ..moveTo(19, 21)
          ..lineTo(12, 17)
          ..lineTo(5, 21)
          ..lineTo(5, 5)
          ..arcToPoint(const Offset(7, 3), radius: const Radius.circular(2))
          ..lineTo(17, 3)
          ..arcToPoint(const Offset(19, 5), radius: const Radius.circular(2))
          ..close();
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas.save();
    canvas.scale(scale);
    final path = _path();
    if (filled) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_VoteIconPainter old) =>
      old.kind != kind || old.color != color || old.filled != filled;
}
