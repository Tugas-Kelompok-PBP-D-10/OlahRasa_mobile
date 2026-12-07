import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/django_api_client.dart';
import '../services/recipe_api.dart';
import '../theme/app_theme.dart';
import '../utils/request_id.dart';

class RecipeSubmissionPage extends StatefulWidget {
  const RecipeSubmissionPage({
    super.key,
    required this.api,
    this.onRequireLogin,
  });

  final RecipeApi api;
  final VoidCallback? onRequireLogin;

  @override
  State<RecipeSubmissionPage> createState() => _RecipeSubmissionPageState();
}

class _RecipeSubmissionPageState extends State<RecipeSubmissionPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _servings = TextEditingController(text: '2');
  final _instructions = TextEditingController();
  final _picker = ImagePicker();
  final List<_IngredientFields> _ingredients = [_IngredientFields()];
  XFile? _photo;
  final String _submissionId = generateRequestId();
  bool _submitting = false;
  String? _photoError;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _servings.dispose();
    _instructions.dispose();
    for (final ingredient in _ingredients) {
      ingredient.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1800,
        imageQuality: 85,
      );
      if (image == null) return;
      final size = await image.length();
      if (!mounted) return;
      if (size > 5 * 1024 * 1024) {
        setState(() {
          _photo = null;
          _photoError = 'Ukuran foto maksimal 5 MB.';
        });
        return;
      }
      setState(() {
        _photo = image;
        _photoError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _photoError = 'Foto tidak dapat dipilih. Coba lagi.');
    }
  }

  void _addIngredient() {
    if (_ingredients.length >= 50) return;
    setState(() => _ingredients.add(_IngredientFields()));
  }

  void _removeIngredient(int index) {
    if (_ingredients.length == 1) return;
    final removed = _ingredients.removeAt(index);
    removed.dispose();
    setState(() {});
  }

  Future<void> _submit() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) return;
    if (_photoError != null) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final ingredients = _ingredients.map((fields) {
        final amount = num.parse(fields.amount.text.trim());
        return <String, dynamic>{
          'name': fields.name.text.trim(),
          'amount': amount,
          'unit': fields.unit.text.trim(),
        };
      }).toList();
      final imageBytes = _photo == null ? null : await _photo!.readAsBytes();
      final response = await widget.api.submitRecipe(
        submissionId: _submissionId,
        title: _title.text.trim(),
        description: _description.text.trim(),
        servings: int.parse(_servings.text.trim()),
        ingredients: ingredients,
        instructions: _instructions.text.trim(),
        imageBytes: imageBytes,
        imageName: _photo?.name,
      );
      if (!mounted) return;
      if (response['success'] != true) {
        throw const DjangoApiException(
          statusCode: 502,
          message: 'Server belum mengonfirmasi pengiriman resep.',
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['duplicate'] == true
                ? 'Resep ini sudah berhasil dikirim sebelumnya.'
                : 'Resep berhasil dikirim.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } on DjangoApiException catch (error) {
      if (!mounted) return;
      _showError(error.message);
      if (error.requiresAuthentication) {
        widget.onRequireLogin?.call();
        Navigator.of(context).pop(false);
      }
    } catch (_) {
      if (!mounted) return;
      _showError('Pengiriman gagal. Coba lagi dengan koneksi yang stabil.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Kirim Resep'),
      foregroundColor: AppColors.green,
      backgroundColor: Colors.white,
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          TextFormField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Nama resep',
              border: OutlineInputBorder(),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Nama resep wajib diisi.'
                : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _description,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Deskripsi',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _servings,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Jumlah porsi',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final servings = int.tryParse(value?.trim() ?? '');
              if (servings == null || servings < 1) {
                return 'Masukkan jumlah porsi minimal 1.';
              }
              return null;
            },
          ),
          const SizedBox(height: 22),
          _sectionHeading('Bahan dan takaran'),
          const SizedBox(height: 10),
          for (var i = 0; i < _ingredients.length; i++) _ingredientRow(i),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _ingredients.length < 50 ? _addIngredient : null,
              icon: const Icon(Icons.add),
              label: const Text('Tambah bahan'),
            ),
          ),
          const SizedBox(height: 14),
          _sectionHeading('Langkah memasak'),
          const SizedBox(height: 10),
          TextFormField(
            controller: _instructions,
            minLines: 5,
            maxLines: 10,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Tulis satu langkah pada setiap baris.',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value == null ||
                    value.trim().isEmpty ||
                    value.trim().split(RegExp(r'[\r\n]+')).isEmpty
                ? 'Tambahkan langkah memasak.'
                : null,
          ),
          const SizedBox(height: 22),
          _sectionHeading('Foto (opsional)'),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _submitting ? null : _pickPhoto,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(_photo == null ? 'Pilih foto' : 'Ganti foto'),
          ),
          if (_photo != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(_photo!.name, overflow: TextOverflow.ellipsis),
            ),
          if (_photoError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _photoError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submitting ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.orange,
                minimumSize: const Size.fromHeight(50),
              ),
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Kirim resep'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _ingredientRow(int index) {
    final fields = _ingredients[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: TextFormField(
              controller: fields.name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Bahan ${index + 1}',
                border: const OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama bahan wajib diisi.'
                  : null,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: fields.amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Takaran',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final amount = num.tryParse(value?.trim() ?? '');
                if (amount == null || amount <= 0) {
                  return 'Isi jumlah.';
                }
                return null;
              },
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: fields.unit,
              decoration: const InputDecoration(
                labelText: 'Satuan',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Isi satuan.' : null,
            ),
          ),
          IconButton(
            onPressed: _ingredients.length > 1
                ? () => _removeIngredient(index)
                : null,
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: 'Hapus bahan',
            color: Colors.redAccent,
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String text) => Text(
    text,
    style: Theme.of(context).textTheme.titleLarge
        ?.copyWith(color: AppColors.green, fontWeight: FontWeight.w800),
  );
}

class _IngredientFields {
  final name = TextEditingController();
  final amount = TextEditingController();
  final unit = TextEditingController();

  void dispose() {
    name.dispose();
    amount.dispose();
    unit.dispose();
  }
}
