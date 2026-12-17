class FoodItem {
  final String name;
  final String serving;
  final double kcal, protein, carbs, fat, fibre;
  final String diet; // veg, vegan, nonveg
  const FoodItem(this.name, this.serving, this.kcal, this.protein, this.carbs,
      this.fat, this.fibre,
      {this.diet = 'veg'});
}

class MealEntry {
  final String name;
  final String slot;
  final double kcal, protein, carbs, fat, fibre;
  final bool estimated;
  const MealEntry({
    required this.name,
    required this.slot,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fibre,
    this.estimated = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'slot': slot,
        'kcal': kcal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fibre': fibre,
        'estimated': estimated,
      };

  factory MealEntry.fromJson(Map<String, dynamic> j) => MealEntry(
        name: j['name'] as String? ?? '',
        slot: j['slot'] as String? ?? 'Snack',
        kcal: (j['kcal'] as num?)?.toDouble() ?? 0,
        protein: (j['protein'] as num?)?.toDouble() ?? 0,
        carbs: (j['carbs'] as num?)?.toDouble() ?? 0,
        fat: (j['fat'] as num?)?.toDouble() ?? 0,
        fibre: (j['fibre'] as num?)?.toDouble() ?? 0,
        estimated: j['estimated'] as bool? ?? false,
      );
}

const mealSlots = ['Breakfast', 'Mid-morning', 'Lunch', 'Evening snack', 'Dinner'];

/// Approximate values per typical serving. Reference data should be reviewed
/// against a verified nutrition source (e.g. IFCT) before release.
const indianFoods = <FoodItem>[
  FoodItem('Roti / chapati (1 medium)', '1 roti', 105, 3.2, 20, 1.5, 2.5),
  FoodItem('Plain paratha', '1 piece', 260, 5, 36, 10, 3),
  FoodItem('Steamed rice', '1 cup (150 g)', 200, 4, 44, 0.4, 0.6, diet: 'vegan'),
  FoodItem('Jeera rice', '1 cup', 240, 4.5, 45, 4.5, 1),
  FoodItem('Dal tadka', '1 bowl (200 g)', 190, 10, 24, 6, 6),
  FoodItem('Rajma curry', '1 bowl', 210, 11, 31, 5, 8),
  FoodItem('Chana masala', '1 bowl', 230, 11, 33, 7, 9),
  FoodItem('Palak paneer', '1 bowl', 260, 13, 9, 19, 3),
  FoodItem('Paneer bhurji', '1 bowl', 280, 16, 7, 21, 2),
  FoodItem('Mixed vegetable sabzi', '1 bowl', 120, 3, 14, 6, 4, diet: 'vegan'),
  FoodItem('Aloo gobi', '1 bowl', 160, 4, 20, 7, 4, diet: 'vegan'),
  FoodItem('Idli', '2 pieces', 130, 4, 26, 0.5, 1.5, diet: 'vegan'),
  FoodItem('Plain dosa', '1 piece', 170, 4, 28, 4.5, 1.5),
  FoodItem('Masala dosa', '1 piece', 290, 6, 42, 11, 3),
  FoodItem('Sambar', '1 bowl', 110, 5, 16, 3, 4, diet: 'vegan'),
  FoodItem('Upma', '1 bowl', 230, 5, 33, 8, 3),
  FoodItem('Poha', '1 plate', 250, 5, 40, 8, 3, diet: 'vegan'),
  FoodItem('Vegetable khichdi', '1 bowl', 240, 9, 40, 5, 5),
  FoodItem('Curd / dahi', '1 bowl (150 g)', 90, 5, 7, 5, 0),
  FoodItem('Buttermilk (chaas)', '1 glass', 40, 2, 4, 1.5, 0),
  FoodItem('Moong dal chilla', '2 pieces', 180, 12, 22, 5, 4),
  FoodItem('Egg, boiled', '1 egg', 78, 6.3, 0.6, 5.3, 0, diet: 'nonveg'),
  FoodItem('Egg bhurji', '2 eggs', 200, 13, 3, 15, 0.5, diet: 'nonveg'),
  FoodItem('Chicken curry', '1 bowl', 300, 27, 8, 18, 2, diet: 'nonveg'),
  FoodItem('Grilled chicken breast', '100 g', 165, 31, 0, 3.6, 0, diet: 'nonveg'),
  FoodItem('Fish curry', '1 bowl', 240, 24, 6, 13, 1, diet: 'nonveg'),
  FoodItem('Banana', '1 medium', 105, 1.3, 27, 0.4, 3, diet: 'vegan'),
  FoodItem('Apple', '1 medium', 95, 0.5, 25, 0.3, 4.4, diet: 'vegan'),
  FoodItem('Papaya', '1 cup', 62, 0.7, 16, 0.4, 2.5, diet: 'vegan'),
  FoodItem('Mixed nuts', '1 handful (28 g)', 170, 5, 6, 15, 2, diet: 'vegan'),
  FoodItem('Roasted chana', '1/2 cup', 180, 10, 30, 3, 8, diet: 'vegan'),
  FoodItem('Masala chai with milk and sugar', '1 cup', 90, 2.5, 12, 3.5, 0),
  FoodItem('Samosa', '1 piece', 260, 4, 28, 15, 2.5),
  FoodItem('Coconut water', '1 glass', 45, 0.5, 9, 0.5, 1, diet: 'vegan'),
];
