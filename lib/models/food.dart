class Food {
  final String id;
  final String name;
  final String thumbnail;
  final double basePrice;
  final double rating;
  final int cookTime;

  /// Daftar bahan default (x1 = gratis)
  final List<String> ingredients;

  /// Harga tambahan PER 1 extra (di atas x1)
  final Map<String, int> ingredientPrices;

  Food({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.basePrice,
    required this.rating,
    required this.cookTime,
    required this.ingredients,
    required this.ingredientPrices,
  });

  /// Hitung biaya tambahan bahan
  /// x1 = gratis, x2+ baru dihitung
  double calculateIngredientExtra(Map<String, int> ingredientCounts) {
    double total = 0;

    ingredientCounts.forEach((ingredient, count) {
      if (count > 1) {
        final price = ingredientPrices[ingredient] ?? 0;
        total += (count - 1) * price;
      }
    });

    return total;
  }

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['idMeal'],
      name: json['strMeal'],
      thumbnail: json['strMealThumb'],

      // Harga dasar MASUK AKAL
      basePrice: 18000 + (json['idMeal'].hashCode % 5000),

      rating: 4.0 + (json['idMeal'].hashCode % 10) / 10,
      cookTime: 15 + (json['idMeal'].hashCode % 20),

      ingredients: const [
        'Chicken',
        'Garlic',
        'Salt',
        'Pepper',
        'Special Sauce',
      ],

      // Harga bahan murah & logis
      ingredientPrices: const {
        'Chicken': 3000,
        'Garlic': 1000,
        'Salt': 500,
        'Pepper': 800,
        'Special Sauce': 2000,
      },
    );
  }
}
