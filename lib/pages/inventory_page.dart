import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:olahrasa_mobile/models/bahan.dart';
import 'package:olahrasa_mobile/models/recipe_models.dart';
import 'package:olahrasa_mobile/pages/recipe_detail_page.dart';
import 'package:olahrasa_mobile/pages/recipe_page.dart';
import 'package:olahrasa_mobile/services/auth_state.dart';
import 'package:olahrasa_mobile/services/inventori_api.dart';
import 'package:olahrasa_mobile/services/recipe_api.dart';
import 'package:olahrasa_mobile/theme/app_theme.dart';
import 'package:olahrasa_mobile/widgets/bahan_form.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<StatefulWidget> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  late final http.Client _client;
  late final InventoriApi api;
  late final RecipeApi recipeApi;
  late final String _token;
  late Future<List<Bahan>> bahans;
  late Future<List<Recipe>> recipes;
  bool _isEditing = false;
  bool _isSaving = false;
  final Map<String, _BahanDraft> _pendingEdits = {};

  @override
  void initState() {
    super.initState();
    _client = http.Client();
    api = InventoriApi(client: _client);
    recipeApi = RecipeApi(session: context.read<CookieRequest>());

    final auth = context.read<AuthState>();
    final token = auth.token;
    if (auth.isLoggedIn && token != null) {
      _token = token;
      bahans = api.getBahans(token: token).catchError((e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal mengambil bahan.')),
          );
        }
        return <Bahan>[];
      });
      recipes = getRecipes();
    } else {
      bahans = Future.value([]);
      recipes = Future.value([]);
    }
  }

  Future<List<Recipe>> getRecipes() async {
    try {
      final query = await buildQuery();
      if (query.isEmpty) return <Recipe>[];
      SpoonacularSearchPage recipePage = await recipeApi.searchSpoonacular(
        query,
      );
      return recipePage.recipes;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal mengambil resep.')));
      }
      return <Recipe>[];
    }
  }

  Future<String> buildQuery() async {
    final items = await bahans;
    return items.map((item) => item.name.trim()).join(' ');
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  void _openDetail(Recipe recipe) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailPage(
          recipeId: recipe.id,
          external: recipe.isExternal,
          spoonacularId: recipe.spoonacularId,
          isSpoonacularSearchResult: recipe.isSpoonacularSearchResult,
        ),
      ),
    );
  }

  Future<void> _reload() async {
    try {
      final future = api.getBahans(token: _token);
      await future;
      if (!mounted) return;
      setState(() {
        bahans = future;
      });
      final futureRecipes = getRecipes();
      await futureRecipes;
      if (!mounted) return;
      setState(() {
        recipes = futureRecipes;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal mengambil bahan.')));
      }
    }
  }

  Future<void> _deleteBahan(String id) async {
    try {
      await api.deleteBahan(id: id, token: _token);
      _pendingEdits.remove(id);
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Bahan berhasil dihapus.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus bahan.')));
    }
  }

  Future<void> _toggleEditOrSave() async {
    if (_isSaving) return;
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
      (draft) =>
          draft.name.trim().isEmpty || draft.stock == null || draft.stock! < 1,
    );
    if (hasInvalid) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pastikan input valid.')));
      return;
    }

    setState(() {
      _isSaving = true;
    });
    try {
      await Future.wait(
        _pendingEdits.entries.map(
          (entry) => api.updateBahan(
            id: entry.key,
            name: entry.value.name.trim(),
            stock: entry.value.stock!,
            token: _token,
          ),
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menyimpan perubahan.')));
    }
  }

  Future<void> _showAddBahanDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final stockController = TextEditingController();
    bool isSubmitting = false;

    final didAdd = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (_, setDialogState) {
            return PopScope(
              canPop: !isSubmitting,
              child: AlertDialog(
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
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: Text(
                          'Harap masukkan nama bahan dalam bahasa Inggris.',
                          style: TextStyle(color: Color(0xFF5F7570)),
                        ),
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
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Stok',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Stok tidak boleh kosong';
                          }
                          final parsed = int.tryParse(value.trim());
                          if (parsed == null || parsed < 1) {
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
                        : () => Navigator.of(dialogContext).pop(false),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appTheme.colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;

                            setDialogState(() => isSubmitting = true);
                            try {
                              await api.addBahan(
                                name: nameController.text.trim(),
                                stock: int.parse(stockController.text.trim()),
                                token: _token,
                              );
                              if (!dialogContext.mounted) return;
                              Navigator.of(dialogContext).pop(true);
                            } catch (e) {
                              if (dialogContext.mounted) {
                                setDialogState(() => isSubmitting = false);
                              }
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Gagal menambahkan bahan'),
                                ),
                              );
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
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    stockController.dispose();

    if (didAdd == true && mounted) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!context.read<AuthState>().isLoggedIn) {
      return Center(
        child: Text('Silakan login terlebih dahulu untuk melihat Inventori.'),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: SingleChildScrollView(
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
            Center(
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
                        FutureBuilder(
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
                              color: appTheme.colorScheme.primary,
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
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
                                      onChanged: (name, stock) {
                                        _pendingEdits[bahan.id!] = _BahanDraft(
                                          name: name,
                                          stock: stock,
                                        );
                                      },
                                    );
                                  } else {
                                    return BahanCard(
                                      bahan,
                                      onDelete: () => _deleteBahan(bahan.id!),
                                    );
                                  }
                                },
                              ),
                            );
                          },
                        ),
                        IconButton(
                          onPressed: _showAddBahanDialog,
                          iconSize: 45,
                          icon: const Icon(
                            Icons.add_circle,
                            color: Color(0xFF2E6B5E),
                          ),
                          tooltip: 'Tambah Bahan',
                        ),
                        ElevatedButton(
                          onPressed: _isSaving ? null : _toggleEditOrSave,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isEditing
                                ? appTheme.colorScheme.secondary
                                : appTheme.colorScheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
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
            FutureBuilder(
              future: recipes,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasData) {
                  final items = snapshot.data ?? const <Recipe>[];
                  if (items.isNotEmpty) {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final recipe = items[index];
                        return RecipeCard(
                          recipe: recipe,
                          onTap: () => _openDetail(recipe),
                        );
                      },
                      itemCount: items.length,
                    );
                  } else {
                    return Text('Tidak ada resep yang cocok.');
                  }
                } else {
                  return Text('Tidak dapat mengambil resep.');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class BahanCard extends StatelessWidget {
  final Bahan item;
  final VoidCallback? onDelete;

  const BahanCard(this.item, {super.key, this.onDelete});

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
