import 'package:flutter/material.dart';
import '../models/food.dart';
import 'checkout_screen.dart';

class OrderScreen extends StatefulWidget {
  final Food food;

  const OrderScreen({super.key, required this.food});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  int quantity = 1;
  bool showAllIngredients = false;

  late Map<String, int> ingredientCounts;

  @override
  void initState() {
    super.initState();
    ingredientCounts = {
      for (var ingredient in widget.food.ingredients) ingredient: 1,
    };
  }

  int roundUpPrice(double value) {
    return ((value + 999) ~/ 1000) * 1000;
  }

  double get ingredientExtraCost {
    double total = 0;
    ingredientCounts.forEach((name, count) {
      if (count > 1) {
        total += (count - 1) * (widget.food.ingredientPrices[name] ?? 0);
      }
    });
    return total;
  }

  int get totalPrice {
    final base = widget.food.basePrice * quantity;
    final extras = ingredientExtraCost * quantity;
    return roundUpPrice(base + extras);
  }

  @override
  Widget build(BuildContext context) {
    final ingredientsToShow = showAllIngredients
        ? ingredientCounts.keys.toList()
        : ingredientCounts.keys.take(3).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.food.name,
          style: const TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Image.network(
              widget.food.thumbnail,
              height: 240,
              width: double.infinity,
              fit: BoxFit.cover,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & meta
                  Text(
                    widget.food.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 18),
                      const SizedBox(width: 4),
                      Text(widget.food.rating.toStringAsFixed(1)),
                      const SizedBox(width: 16),
                      const Icon(
                        Icons.timer_outlined,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text('${widget.food.cookTime} menit'),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Quantity
                  const Text(
                    'Jumlah Pesanan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      IconButton(
                        onPressed: quantity > 1
                            ? () => setState(() => quantity--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('$quantity', style: const TextStyle(fontSize: 16)),
                      IconButton(
                        onPressed: () => setState(() => quantity++),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Ingredients
                  const Text(
                    'Bahan Tambahan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 8),

                  ...ingredientsToShow.map((ingredient) {
                    final count = ingredientCounts[ingredient]!;
                    final price = widget.food.ingredientPrices[ingredient] ?? 0;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(ingredient),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 18),
                              onPressed: count > 1
                                  ? () => setState(
                                      () => ingredientCounts[ingredient] =
                                          count - 1,
                                    )
                                  : null,
                            ),
                            Text('x$count'),
                            IconButton(
                              icon: const Icon(Icons.add, size: 18),
                              onPressed: () => setState(
                                () => ingredientCounts[ingredient] = count + 1,
                              ),
                            ),
                            if (count > 1)
                              Text(
                                ' +Rp ${roundUpPrice(price.toDouble())}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  }),

                  if (ingredientCounts.length > 3)
                    TextButton(
                      onPressed: () => setState(
                        () => showAllIngredients = !showAllIngredients,
                      ),
                      child: Text(
                        showAllIngredients ? 'Tutup' : 'Lihat lainnya',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Bottom bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Rp $totalPrice',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CheckoutScreen(
                      food: widget.food,
                      quantity: quantity,
                      ingredientCounts: ingredientCounts,
                    ),
                  ),
                );
              },
              child: const Text('Lanjutkan'),
            ),
          ],
        ),
      ),
    );
  }
}
