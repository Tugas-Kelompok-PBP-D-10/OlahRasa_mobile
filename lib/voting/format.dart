// lib/voting/format.dart

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// "Disimpan 26 Okt 2026" (sama dengan Figma). Waktu dikonversi ke zona perangkat.
String savedLabel(DateTime? savedAt) {
  if (savedAt == null) return 'Disimpan';
  final d = savedAt.toLocal();
  return 'Disimpan ${d.day} ${_months[d.month - 1]} ${d.year}';
}

/// Baris info kartu, mis. "Persiapan 10 menit • Masak 20 menit • 4 porsi".
/// Bagian yang kosong dilewati.
String recipeInfoLine({int? preparation, int? cooking, int? servings}) {
  final parts = <String>[
    if (preparation != null) 'Persiapan $preparation menit',
    if (cooking != null) 'Masak $cooking menit',
    if (servings != null) '$servings porsi',
  ];
  return parts.join(' • ');
}
