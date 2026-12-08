// lib/voting/format.dart

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// "Disimpan 18 Nov 2026" (sama dengan website). Waktu dikonversi ke zona perangkat.
String savedLabel(DateTime? savedAt) {
  if (savedAt == null) return 'Disimpan';
  final d = savedAt.toLocal();
  return 'Disimpan ${d.day} ${_months[d.month - 1]} ${d.year}';
}

/// Baris info kartu, mis. "Persiapan 5 menit • Masak 15 menit • 2 porsi".
/// Sama dengan website: nilai kosong atau 0 dilewati.
String recipeInfoLine({int? preparation, int? cooking, int? servings}) {
  final parts = <String>[
    if (preparation != null && preparation > 0) 'Persiapan $preparation menit',
    if (cooking != null && cooking > 0) 'Masak $cooking menit',
    if (servings != null && servings > 0) '$servings porsi',
  ];
  return parts.join(' • ');
}
