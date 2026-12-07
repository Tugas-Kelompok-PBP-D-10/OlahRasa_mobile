// lib/voting/recipe_detail_placeholder_page.dart
//
// PLACEHOLDER detail resep ("Coming Soon"). Susunan section mengikuti modal detail di website
// (_recipe_modal.html): judul + tombol tutup, foto, deskripsi, sumber, informasi nutrisi,
// bahan, cara memasak, dan panel "Masak Lagi".
//
// CARA MENGGANTI saat modul Resep sudah ada:
//   1. Ubah isi fungsi [openRecipeDetail] di bawah supaya membuka halaman detail milik modul
//      Resep (satu-satunya tempat yang dipanggil BookmarkPage).
//   2. Atau isi tiap bagian bertanda `TODO(Resep)` dengan data/widget resep, lalu hapus
//      widget _ComingSoon-nya. File ini boleh dihapus bila halaman Resep dipakai sepenuhnya.
import 'package:flutter/material.dart';

import 'models/bookmark_item.dart';
import 'voting_colors.dart';

/// Titik masuk tunggal dari kartu bookmark ke detail resep.
Future<void> openRecipeDetail(BuildContext context, BookmarkItem item) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true, // tampil seperti modal di website, tombol tutup di kanan atas
      builder: (_) => RecipeDetailPlaceholderPage(item: item),
    ),
  );
}

// Warna modal website (recipe-card-modal.css).
const Color _ink = Color(0xFF1F2937);
const Color _body = Color(0xFF4B5563);
const Color _grey = Color(0xFF6B7280);
const Color _rowLine = Color(0xFFEEF0F2);

class RecipeDetailPlaceholderPage extends StatelessWidget {
  const RecipeDetailPlaceholderPage({super.key, required this.item});

  /// Data yang sudah ada dari bookmark (id resep, judul, foto).
  final BookmarkItem item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _Header(title: item.title),
            const SizedBox(height: 12),
            const Text(
              'Detail resep ini akan tersedia setelah modul Resep selesai.',
              style: TextStyle(color: _grey, fontSize: 14),
            ),
            const SizedBox(height: 8),
            _Image(imageUrl: item.imageUrl),

            // TODO(Resep): deskripsi, sumber ("Sumber: ..."), dan waktu memasak.
            const _ComingSoon('Deskripsi resep'),
            const SizedBox(height: 8),
            const Text('Sumber: Coming Soon', style: TextStyle(color: _grey, fontSize: 12)),

            // TODO(Resep): isi nilai nutrisi per porsi dan total.
            const _Section(
              title: 'Informasi nutrisi',
              children: [
                Text(
                  'Nilai dasar ditampilkan per porsi.',
                  style: TextStyle(color: _grey, fontSize: 13),
                ),
                SizedBox(height: 8),
                _NutritionRow('Kalori'),
                _NutritionRow('Protein'),
                _NutritionRow('Karbohidrat'),
                _NutritionRow('Lemak'),
                SizedBox(height: 14),
                _ComingSoon('Perkiraan total untuk jumlah porsi'),
              ],
            ),

            // TODO(Resep): kalkulator porsi + daftar bahan.
            const _Section(
              title: 'Bahan',
              children: [_ComingSoon('Daftar bahan')],
            ),

            // TODO(Resep): langkah-langkah memasak (daftar bernomor).
            const _Section(
              title: 'Cara memasak',
              children: [_ComingSoon('Langkah memasak')],
            ),

            // TODO(Resep): aktifkan konfirmasi + tombol "Masak Lagi" (butuh login dan endpoint Resep).
            const SizedBox(height: 24),
            const _CompletionPanel(),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: VotingColors.greenDark,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.22,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Semantics(
          button: true,
          label: 'Tutup detail resep',
          child: InkResponse(
            onTap: () => Navigator.of(context).maybePop(),
            radius: 24,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 20, color: Color(0xFF4B5563)),
            ),
          ),
        ),
      ],
    );
  }
}

class _Image extends StatelessWidget {
  const _Image({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: Text(
        'Foto belum tersedia',
        style: TextStyle(color: VotingColors.muted, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
    return Container(
      height: 180,
      margin: const EdgeInsets.fromLTRB(0, 8, 0, 18),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: imageUrl.isEmpty
          ? placeholder
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (context, error, stack) => placeholder,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
            ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _NutritionRow extends StatelessWidget {
  const _NutritionRow(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _rowLine)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: VotingColors.greenDark,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          // TODO(Resep): ganti dengan nilai, mis. '450 kcal'.
          const Text('Coming Soon', style: TextStyle(color: _body, fontSize: 14)),
        ],
      ),
    );
  }
}

/// Kotak abu-abu bertuliskan "Coming Soon" untuk bagian yang belum ada isinya.
class _ComingSoon extends StatelessWidget {
  const _ComingSoon(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
      decoration: BoxDecoration(
        color: VotingColors.softBg,
        border: Border.all(color: VotingColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: _grey, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text(
            'Coming Soon',
            style: TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Panel "Masak Lagi" seperti di website, dinonaktifkan sampai modul Resep tersedia.
class _CompletionPanel extends StatelessWidget {
  const _CompletionPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF8),
        border: Border.all(color: const Color(0xFFF3D5CA)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(value: false, onChanged: null),
              ),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Saya mengonfirmasi sudah memasak resep ini.',
                  style: TextStyle(color: Color(0xFF374151), fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: null,
            style: FilledButton.styleFrom(
              disabledBackgroundColor: const Color(0x80E87A5D),
              disabledForegroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: const Text('+ Masak Lagi', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 12),
          const Text(
            'Coming Soon',
            style: TextStyle(color: VotingColors.greenDark, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
