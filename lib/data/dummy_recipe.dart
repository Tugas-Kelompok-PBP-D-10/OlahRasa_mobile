class DummyRecipe {
  const DummyRecipe({
    required this.id,
    required this.title,
    required this.category,
    required this.prepTimeMinutes,
    required this.isSustainable,
  });

  final int id;
  final String title;
  final String category;
  final int prepTimeMinutes;
  final bool isSustainable;
}

const List<DummyRecipe> dummyRecipes = [
  DummyRecipe(
    id: 1,
    title: 'Tumis Tempe Kacang Panjang',
    category: 'Plant-Based',
    prepTimeMinutes: 15,
    isSustainable: true,
  ),
  DummyRecipe(
    id: 2,
    title: 'Nasi Goreng Sisa Kemarin',
    category: 'Zero-Waste',
    prepTimeMinutes: 10,
    isSustainable: true,
  ),
  DummyRecipe(
    id: 3,
    title: 'Sup Tahu Sayur Hangat',
    category: 'Budget & Healthy',
    prepTimeMinutes: 20,
    isSustainable: true,
  ),
];
