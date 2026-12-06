import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/browser_client.dart';

import 'package:olahrasa_mobile/models/bahan.dart';
import 'package:olahrasa_mobile/services/inventori_api.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<StatefulWidget> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {

  late final BrowserClient _client;
  late final InventoriApi api;
  late Future<List<Bahan>> bahans;
  bool _isEditing = false;
  bool _isSaving = false;
  final Map<String, _BahanDraft> _pendingEdits = {};
  
  @override
  void initState() {
    super.initState();
    _client = BrowserClient();
    api = InventoriApi(client: _client);
    try {
      bahans = api.getBahans();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _reload() async {
    final future = api.getBahans();
    setState(() {
      bahans = future;
    });
    try {
      await future;
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _deleteBahan(String id) async {
    try {
      await api.deleteBahan(id);
      _pendingEdits.remove(id);
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bahan berhasil dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus bahan.')),
      );
    }
  }

  Future<void> _toggleEditOrSave() async {
    if (!_isEditing) {
      setState(() {
        _isEditing = true;
      });
      return;
    }
    if (_pendingEdits.isEmpty) {
      setState(() {
        _isEditing = false;
      });
      return;
    }

    final hasInvalid = _pendingEdits.values.any(
      (draft) => draft.name.isEmpty || draft.name == ''
                  || draft.stock == null || draft.stock! < 1
    );
    if (hasInvalid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pastikan input valid.'))
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });
    try {
      await Future.wait(
        _pendingEdits.entries.map(
          (entry) => api.updateBahan(entry.key, entry.value.name, entry.value.stock!)
        ),
      );

      _pendingEdits.clear();
      if (!mounted) return;
      setState(() {
        _isEditing = false;
        _isSaving = false;
      });
      await _reload();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan perubahan.')),
      );
    }
  }

  Future<void> _showAddBahanDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final stockController = TextEditingController();
    bool isSubmitting = false;

    await showDialog(
      context: context,
      barrierDismissible: !isSubmitting,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Tambah Bahan',
                style: TextStyle(
                  color: Color(0xFF2E6B5E),
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        style: TextStyle(
                          color: Color(0xFF5F7570),
                        ),
                        'Harap masukkan nama bahan dalam bahasa Inggris.'
                        )
                    ),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama bahan',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama bahan tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: stockController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Stok',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Stok tidak boleh kosong';
                        }
                        final parsed = int.tryParse(value.trim());
                        if (parsed! < 1) {
                          return 'Stok minimal 1';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E6B5E),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() => isSubmitting = true);
                          try {
                            await api.addBahan(
                              nameController.text.trim(),
                              int.parse(stockController.text.trim()),
                            );
                            if (!dialogContext.mounted) return;
                            Navigator.of(dialogContext).pop();
                            _reload(); // Refresh the inventory list
                          } catch (e) {
                            setDialogState(() => isSubmitting = false);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Gagal menambahkan bahan')),
                            );
                            formKey.currentState!.reset();
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Tambah'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    stockController.dispose();
  }

 @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          const Text(
            "Inventori",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE0835A),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Card(
                  color: Colors.white,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  "Bahan",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Color(0xFF2E6B5E),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  "Stok",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Color(0xFF2E6B5E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 16),
                        Expanded(
                          child: FutureBuilder(
                            future: bahans,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF2E6B5E),
                                  ),
                                );
                              }

                              if (snapshot.hasError) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Gagal memuat inventori. ${snapshot.error}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        ElevatedButton.icon(
                                          onPressed: _reload,
                                          icon: const Icon(Icons.refresh),
                                          label: const Text('Muat ulang'),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              final items = snapshot.data ?? const <Bahan>[];
                              if (items.isEmpty) {
                                return const Center(
                                  child: Text(
                                    'Tidak ada bahan dalam inventori.',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                );
                              }

                              return RefreshIndicator(
                                onRefresh: _reload,
                                color: const Color(0xFF2E6B5E),
                                child: ListView.separated(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: items.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 8),
                                  itemBuilder: (context, index) {
                                    final bahan = items[index];
                                    if (_isEditing) {
                                      return BahanFormCard(
                                        key: ValueKey(bahan.id),
                                        initialName: bahan.name,
                                        initialStock: bahan.stock,
                                        onDelete: () => _deleteBahan(bahan.id!),
                                        onChanged:(name, stock) {
                                          _pendingEdits[bahan.id!] = _BahanDraft(name: name, stock: stock);
                                        },
                                      );
                                    } else {
                                      return BahanCard(
                                        bahan,
                                        isEditing: _isEditing,
                                        onDelete: () => _deleteBahan(bahan.id!),
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                        IconButton(
                          onPressed: _showAddBahanDialog,
                          iconSize: 45,
                          icon: const Icon(Icons.add_circle, color: Color(0xFF2E6B5E)),
                          tooltip: 'Tambah Bahan',
                        ),
                        ElevatedButton(
                          onPressed: _isSaving ? null : _toggleEditOrSave,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isEditing 
                              ? const Color(0xFFE0835A)
                              : const Color(0xFF2E6B5E),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: _isSaving
                            ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : Text(_isEditing ? 'Selesai' : 'Edit Inventori'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Rekomendasi Resep",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE0835A),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Coming Soon",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class BahanCard extends StatelessWidget{
  final Bahan item;
  final bool isEditing;
  final VoidCallback? onDelete;
  
  const BahanCard(
    this.item, {
      super.key,
      this.isEditing = false,
      this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7F6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7F6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                item.stock.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E6B5E),
                ),
              ),
            ),
          ),
          if (isEditing) ...[
            const SizedBox(width: 6),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'Hapus ${item.name}',
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(6),
            ),
          ],
        ],
      ),
    );
  }
}

class _BahanDraft {
  final String name;
  final int? stock;

  const _BahanDraft({required this.name, required this.stock});
}

class BahanFormCard extends StatefulWidget {
  final String initialName;
  final int? initialStock;
  final VoidCallback onDelete;
  final void Function(String name, int? stock) onChanged;

  const BahanFormCard({
    super.key,
    this.initialName = '',
    this.initialStock,
    required this.onDelete,
    required this.onChanged,
  });

  @override
  State<BahanFormCard> createState() => _BahanFormCardState();
}

class _BahanFormCardState extends State<BahanFormCard> {
  late final TextEditingController _nameController;
  late final TextEditingController _stockController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _stockController = TextEditingController(
      text: widget.initialStock?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _notifyChanged() {
    final name = _nameController.text.trim();
    final stock = int.tryParse(_stockController.text.trim());
    widget.onChanged(name, stock);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: _nameController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _notifyChanged(),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: 'Ingredient',
                filled: true,
                fillColor: const Color(0xFFF4F7F6),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: const Color(0xFF2E6B5E).withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF2E6B5E),
                    width: 1.5,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Required';
                }
                return null;
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 1,
            child: TextFormField(
              controller: _stockController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => _notifyChanged(),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E6B5E),
              ),
              decoration: InputDecoration(
                hintText: '0',
                filled: true,
                fillColor: const Color(0xFFF4F7F6),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: const Color(0xFF2E6B5E).withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF2E6B5E),
                    width: 1.5,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.redAccent),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.redAccent),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Req';
                }
                final parsed = int.tryParse(value.trim());
                if (parsed == null) {
                  return 'Int';
                }
                if (parsed < 1) {
                  return 'Min 1';
                }
                return null;
              },
            ),
          ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: IconButton(
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'Delete',
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(6),
            ),
          ),
        ],
      ),
    );
  }
}