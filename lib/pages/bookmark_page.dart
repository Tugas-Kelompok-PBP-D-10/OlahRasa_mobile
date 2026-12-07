// lib/pages/bookmark_page.dart
//
// Halaman "Bookmark Saya". Alur aplikasi memakai API Django melalui
// VotingGateway (lib/voting/voting_gateway.dart).
// Susunan layar mengikuti Figma "Mobile / Bookmark"; warna mengikuti website.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../voting/models/bookmark_filters.dart';
import '../voting/models/bookmark_item.dart';
import '../voting/api_voting_gateway.dart';
import '../voting/voting_colors.dart';
import '../voting/voting_gateway.dart';
import '../voting/widgets/bookmark_card.dart';
import 'recipe_detail_page.dart';

enum _Status { loading, ready, error }

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({super.key, this.gateway, this.onRequireLogin});

  /// Sumber data dapat diganti saat pengujian; alur aplikasi memakai API Django.
  final VotingGateway? gateway;
  final VoidCallback? onRequireLogin;

  @override
  State<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  late final VotingGateway _service;
  final _searchController = TextEditingController();
  final _minScoreController = TextEditingController();
  Timer? _debounce;

  /// Filter yang sedang dipakai untuk request, dan yang sedang diubah di form.
  BookmarkFilters _applied = BookmarkFilters.empty;
  BookmarkFilters _pending = BookmarkFilters.empty;

  _Status _status = _Status.loading;
  String _errorMessage = '';
  BookmarkListResult? _data;
  int _page = 1;
  int _requestId =
      0; // mengabaikan respons lama (setara AbortController di website)
  final Set<int> _voteBusy = {};
  final Set<int> _bookmarkBusy = {};

  @override
  void initState() {
    super.initState();
    _service =
        widget.gateway ??
        ApiVotingGateway(session: context.read<CookieRequest>());
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _minScoreController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ data

  Future<void> _load({int? page}) async {
    final target = page ?? _page;
    final myRequest = ++_requestId;
    setState(() {
      _status = _Status.loading;
      _page = target;
    });
    try {
      final result = await _service.fetchBookmarks(_applied, page: target);
      if (!mounted || myRequest != _requestId) return;
      setState(() {
        _data = result;
        _page = result
            .pagination
            .page; // server menggeser ke halaman terakhir bila kelebihan
        _status = _Status.ready;
      });
    } on VotingException catch (e) {
      if (!mounted || myRequest != _requestId) return;
      setState(() {
        _errorMessage = e.message;
        _status = _Status.error;
      });
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _handleActionError(VotingException e) {
    _snack(e.message);
    if (e.requiresAuthentication) widget.onRequireLogin?.call();
  }

  Future<void> _vote(BookmarkItem item, int value) async {
    if (_voteBusy.contains(item.recipeId)) return;
    setState(() => _voteBusy.add(item.recipeId));
    try {
      final summary = await _service.vote(item.recipeId, value);
      if (!mounted) return;
      if (summary.deleted) {
        _snack('Resep dihapus karena mencapai 100 downvote.');
        _load();
        return;
      }
      final data = _data;
      if (data != null) {
        setState(() {
          _data = BookmarkListResult(
            items: [
              for (final e in data.items)
                e.recipeId == item.recipeId ? e.withVotes(summary) : e,
            ],
            pagination: data.pagination,
            total: data.total,
            filteredCount: data.filteredCount,
          );
        });
      }
    } on VotingException catch (e) {
      if (mounted) _handleActionError(e);
    } finally {
      if (mounted) setState(() => _voteBusy.remove(item.recipeId));
    }
  }

  Future<void> _removeBookmark(BookmarkItem item) async {
    if (_bookmarkBusy.contains(item.recipeId)) return;
    setState(() => _bookmarkBusy.add(item.recipeId));
    try {
      await _service.toggleBookmark(item.recipeId);
      if (!mounted) return;
      _snack('Bookmark dilepas.');
      await _load();
    } on VotingException catch (e) {
      if (mounted) _handleActionError(e);
    } finally {
      if (mounted) setState(() => _bookmarkBusy.remove(item.recipeId));
    }
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua bookmark?'),
        content: const Text(
          'Semua resep yang kamu simpan akan dilepas dari daftar ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus semua'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.clearBookmarks();
      if (!mounted) return;
      _snack('Semua bookmark dihapus.');
      await _load(page: 1);
    } on VotingException catch (e) {
      if (mounted) _handleActionError(e);
    }
  }

  // ---------------------------------------------------------------- filter

  void _onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _pending = _pending.copyWith(query: text);
      _applied = _applied.copyWith(query: text);
      _load(page: 1);
    });
  }

  void _applyFilters() {
    _debounce?.cancel();
    FocusScope.of(context).unfocus();
    _pending = _pending.copyWith(
      query: _searchController.text,
      minScore: _minScoreController.text,
    );
    _applied = _pending;
    _load(page: 1);
  }

  void _resetFilters() {
    _debounce?.cancel();
    FocusScope.of(context).unfocus();
    _searchController.clear();
    _minScoreController.clear();
    _pending = BookmarkFilters.empty;
    _applied = BookmarkFilters.empty;
    _load(page: 1);
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: const TextStyle(color: VotingColors.text),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildFilterForm(),
          const SizedBox(height: 20),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final total = _data?.total ?? 0;
    return Row(
      children: [
        Flexible(
          child: Text(
            'Bookmark Saya',
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: VotingColors.greenDark,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (_data != null) ...[
          const SizedBox(width: 10),
          Container(
            constraints: const BoxConstraints(minWidth: 32),
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: VotingColors.badgeYellow,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$total',
              style: const TextStyle(
                color: VotingColors.greenDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
        const Spacer(),
        if (total > 0)
          OutlinedButton(
            onPressed: _clearAll,
            style: OutlinedButton.styleFrom(
              foregroundColor: VotingColors.ink,
              side: const BorderSide(color: VotingColors.ink),
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Hapus semua',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }

  InputDecoration _fieldDecoration({String? hint}) => InputDecoration(
    hintText: hint,
    isDense: true,
    filled: true,
    fillColor: VotingColors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(VotingColors.radiusSm),
      borderSide: const BorderSide(color: VotingColors.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(VotingColors.radiusSm),
      borderSide: const BorderSide(color: Color(0xFF80B088), width: 1.5),
    ),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        color: VotingColors.muted,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _dropdown({
    required String label,
    required String value,
    required Map<String, String> options,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        InputDecorator(
          decoration: _fieldDecoration(),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              items: [
                for (final entry in options.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Cari judul'),
        TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: _fieldDecoration(hint: 'Cari bookmark...'),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _dropdown(
                label: 'Urutan',
                value: _pending.sort,
                options: const {
                  'newest': 'Terbaru',
                  'oldest': 'Terlama',
                  'title': 'Judul A-Z',
                },
                onChanged: (v) =>
                    setState(() => _pending = _pending.copyWith(sort: v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _dropdown(
                label: 'Sumber',
                value: _pending.source,
                options: const {
                  '': 'Semua',
                  'community': 'Resep komunitas',
                  'api': 'Resep dari API',
                },
                onChanged: (v) =>
                    setState(() => _pending = _pending.copyWith(source: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _dropdown(
                label: 'Vote saya',
                value: _pending.vote,
                options: const {
                  '': 'Semua',
                  'up': 'Saya upvote',
                  'down': 'Saya downvote',
                  'none': 'Belum saya vote',
                },
                onChanged: (v) =>
                    setState(() => _pending = _pending.copyWith(vote: v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Skor minimal'),
                  TextField(
                    controller: _minScoreController,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    onSubmitted: (_) => _applyFilters(),
                    decoration: _fieldDecoration(hint: '0'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            FilledButton(
              onPressed: _applyFilters,
              style: FilledButton.styleFrom(
                backgroundColor: VotingColors.up,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Terapkan',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed: _resetFilters,
              style: OutlinedButton.styleFrom(
                foregroundColor: VotingColors.greenDark,
                backgroundColor: VotingColors.greenTint,
                side: const BorderSide(color: VotingColors.greenTintStrong),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Reset',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _messageBox(String message, {Widget? action}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: VotingColors.white,
        border: Border.all(color: VotingColors.line),
        borderRadius: BorderRadius.circular(VotingColors.radiusLg),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: VotingColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 12), action],
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_status) {
      case _Status.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(
            child: CircularProgressIndicator(color: VotingColors.greenDark),
          ),
        );
      case _Status.error:
        return _messageBox(
          _errorMessage.isEmpty
              ? 'Gagal memuat bookmark. Silakan coba lagi.'
              : _errorMessage,
          action: Column(
            children: [
              OutlinedButton(
                onPressed: () => _load(),
                child: const Text('Coba lagi'),
              ),
              if (_errorMessage.toLowerCase().contains('credential') ||
                  _errorMessage.toLowerCase().contains('login') ||
                  _errorMessage.toLowerCase().contains('masuk'))
                TextButton(
                  onPressed: widget.onRequireLogin,
                  child: const Text('Masuk'),
                ),
            ],
          ),
        );
      case _Status.ready:
        return _buildList();
    }
  }

  Widget _buildList() {
    final data = _data!;
    if (data.items.isEmpty) {
      return _messageBox(
        data.total == 0
            ? 'Belum ada bookmark. Simpan resep favoritmu dari halaman resep.'
            : 'Tidak ada bookmark yang cocok dengan pencarian atau filter yang dipilih.',
      );
    }
    return Column(
      children: [
        for (final item in data.items)
          BookmarkCard(
            key: ValueKey(item.id),
            item: item,
            voteBusy: _voteBusy.contains(item.recipeId),
            bookmarkBusy: _bookmarkBusy.contains(item.recipeId),
            onOpen: () => openRecipeDetail(
              context,
              item,
              onRequireLogin: widget.onRequireLogin,
            ),
            onVote: (value) => _vote(item, value),
            onRemoveBookmark: () => _removeBookmark(item),
          ),
        if (data.pagination.numPages > 1) _buildPagination(data.pagination),
      ],
    );
  }

  Widget _buildPagination(PageInfo info) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OutlinedButton(
          onPressed: info.hasPrevious ? () => _load(page: info.page - 1) : null,
          style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
          child: const Text('Sebelumnya'),
        ),
        Text(
          'Halaman ${info.page} dari ${info.numPages}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        OutlinedButton(
          onPressed: info.hasNext ? () => _load(page: info.page + 1) : null,
          style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
          child: const Text('Berikutnya'),
        ),
      ],
    );
  }
}
