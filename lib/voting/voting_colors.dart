// lib/voting/voting_colors.dart
//
// Warna diambil dari CSS website Django (voting.css + recipe-theme.css), bukan dari
// AppColors milik shell, supaya tampilan sama dengan website.
// (Nilai hijau/oranye website: #03695E / #EE8252; AppColors shell: #2E6B5E / #E0835A.)
import 'package:flutter/material.dart';

class VotingColors {
  static const Color ink = Color(0xFF1F2020); // --vote-ink
  static const Color up = Color(0xFFEE8252); // --vote-up / --ors-orange
  static const Color down = Color(0xFF03695E); // --vote-down / --ors-green-dark
  static const Color saved = Color(0xFFFBE07F); // --bookmark-saved
  static const Color badgeYellow = Color(
    0xFFE8CC63,
  ); // --ors-yellow (badge jumlah)
  static const Color greenDark = Color(0xFF03695E);
  static const Color text = Color(0xFF2D241F); // --ors-ink
  static const Color muted = Color(0xFF7A746F); // --ors-muted
  static const Color line = Color(0xFFECE7E2); // --ors-line
  static const Color softBg = Color(0xFFF7F6F3); // --ors-bg-soft
  static const Color white = Color(0xFFFFFEFE); // --ors-white
  static const Color imageBg = Color(0x80D9D9D9); // --card-image-bg
  static const Color greenTint = Color(0x2E80B088); // rgba(128,176,136,.18)
  static const Color greenTintStrong = Color(
    0x5280B088,
  ); // rgba(128,176,136,.32)
  static const Color orangeTint = Color(0x24EE8252);
  static const Color danger = Color(0xFFB84D31);

  static const double radiusLg = 20;
  static const double radiusSm = 10;
}
