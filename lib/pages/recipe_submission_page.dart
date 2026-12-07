import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../services/recipe_api.dart';

class RecipeSubmissionPage extends StatefulWidget {
  final RecipeApi api;

  const RecipeSubmissionPage({super.key, required this.api});

  @override
  State<RecipeSubmissionPage> createState() => _RecipeSubmissionPageState();
}

class _RecipeSubmissionPageState extends State<RecipeSubmissionPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _servingsController = TextEditingController();
  final _picker = ImagePicker();
  final _submissionId = _createUuid();
  final List<_IngredientFields> _ingredients = [_IngredientFields()];
  final List<TextEditingController> _steps = [TextEditingController()];

  XFile? _image;
  Uint8List? _imagePreview;
  bool _saving = false;
  String? _submissionError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _servingsController.dispose();
    for (final ingredient in _ingredients) {
      ingredient.dispose();
    }
    for (final step in _steps) {
      step.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
        maxWidth: 1800,
      );
      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        setState(() => _submissionError = 'Ukuran foto maksimal 5 MB.');
        return;
      }
      final extension = picked.name.split('.').last.toLowerCase();
      if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
        setState(() => _submissionError = 'Gunakan foto JPG, PNG, atau WebP.');
        return;
      }

      setState(() {
        _image = picked;
        _imagePreview = bytes;
        _submissionError = null;
      });
    } catch (_) {
      setState(() => _submissionError = 'Foto belum dapat dipilih. Coba lagi.');
    }
  }

  void _addIngredient() {
    if (_ingredients.length >= 50) return;
    setState(() => _ingredients.add(_IngredientFields()));
  }

  void _removeIngredient(int index) {
    if (_ingredients.length <= 1) return;
    final removed = _ingredients.removeAt(index);
    removed.dispose();
    setState(() {});
  }

  void _addStep() {
    if (_steps.length >= 50) return;
    setState(() => _steps.add(TextEditingController()));
  }

  void _removeStep(int index) {
    if (_steps.length <= 1) return;
    final removed = _steps.removeAt(index);
    removed.dispose();
    setState(() {});
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final ingredients = _ingredients
        .map(
          (ingredient) => {
            'name': ingredient.name.text.trim(),
            'amount': ingredient.amount.text.trim(),
            'unit': ingredient.unit.text.trim(),
          },
        )
        .toList(growable: false);
    final instructions = _steps
        .map((step) => step.text.trim())
        .toList(growable: false);

    setState(() {
      _saving = true;
      _submissionError = null;
    });

    try {
      final session = Provider.of<CookieRequest>(context, listen: false);
      await widget.api.submitRecipe(
        session: session,
        submissionId: _submissionId,
        title: _titleController.text,
        description: _descriptionController.text,
        servings: int.parse(_servingsController.text),
        ingredients: ingredients,
        instructions: instructions,
        image: _image,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _submissionError = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Resep')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
            children: [
              Text(
                'Bagikan resep andalanmu',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              const Text('Resep akan disimpan ke katalog OlahRasa.'),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 255,
                decoration: const InputDecoration(
                  labelText: 'Nama resep',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama resep wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _servingsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah porsi',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final servings = int.tryParse(value?.trim() ?? '');
                  if (servings == null || servings < 1 || servings > 32767) {
                    return 'Isi jumlah porsi dari 1 sampai 32767.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),
              _FormSectionHeader(
                title: 'Foto resep',
                subtitle: 'Opsional · JPG, PNG, atau WebP · maksimal 5 MB',
              ),
              const SizedBox(height: 10),
              if (_imagePreview != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    _imagePreview!,
                    height: 190,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F2EF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(Icons.add_photo_alternate_outlined, size: 42),
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : _pickImage,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(_image == null ? 'Pilih foto' : 'Ganti foto'),
                    ),
                  ),
                  if (_image != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Hapus foto',
                      onPressed: _saving
                          ? null
                          : () => setState(() {
                              _image = null;
                              _imagePreview = null;
                            }),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              _FormSectionHeader(
                title: 'Bahan',
                subtitle: 'Isi nama, jumlah, dan satuan setiap bahan.',
                trailing: TextButton.icon(
                  onPressed: _saving || _ingredients.length >= 50
                      ? null
                      : _addIngredient,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                ),
              ),
              const SizedBox(height: 8),
              ..._ingredients.asMap().entries.map(
                (entry) => _IngredientEditor(
                  key: ObjectKey(entry.value),
                  index: entry.key,
                  fields: entry.value,
                  canRemove: _ingredients.length > 1,
                  onRemove: () => _removeIngredient(entry.key),
                ),
              ),
              const SizedBox(height: 20),
              _FormSectionHeader(
                title: 'Langkah memasak',
                subtitle: 'Tambahkan langkah sesuai urutan.',
                trailing: TextButton.icon(
                  onPressed: _saving || _steps.length >= 50 ? null : _addStep,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                ),
              ),
              const SizedBox(height: 8),
              ..._steps.asMap().entries.map(
                (entry) => _StepEditor(
                  key: ObjectKey(entry.value),
                  index: entry.key,
                  controller: entry.value,
                  canRemove: _steps.length > 1,
                  onRemove: () => _removeStep(entry.key),
                ),
              ),
              if (_submissionError != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _submissionError!,
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _saving ? null : _submit,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(_saving ? 'Mengirim resep…' : 'Kirim resep'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

class _FormSectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _FormSectionHeader({
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final trailingWidgets = trailing == null ? <Widget>[] : <Widget>[trailing!];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 3),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        ...trailingWidgets,
      ],
    );
  }
}

class _IngredientEditor extends StatelessWidget {
  final int index;
  final _IngredientFields fields;
  final bool canRemove;
  final VoidCallback onRemove;

  const _IngredientEditor({
    super.key,
    required this.index,
    required this.fields,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Bahan ${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (canRemove)
                IconButton(
                  tooltip: 'Hapus bahan',
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          TextFormField(
            controller: fields.name,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'Nama bahan',
              border: OutlineInputBorder(),
              counterText: '',
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Isi nama bahan.'
                : null,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: fields.amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Jumlah',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final amount = num.tryParse(value?.trim() ?? '');
                    if (amount == null ||
                        !amount.isFinite ||
                        amount <= 0 ||
                        amount > 1000000000000) {
                      return 'Isi jumlah valid yang lebih dari 0.';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: fields.unit,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: 'Satuan',
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Isi satuan.'
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _StepEditor extends StatelessWidget {
  final int index;
  final TextEditingController controller;
  final bool canRemove;
  final VoidCallback onRemove;

  const _StepEditor({
    super.key,
    required this.index,
    required this.controller,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Langkah ${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (canRemove)
                IconButton(
                  tooltip: 'Hapus langkah',
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          TextFormField(
            controller: controller,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Instruksi',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Isi langkah memasak.'
                : null,
          ),
        ],
      ),
    ),
  );
}

String _createUuid() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
