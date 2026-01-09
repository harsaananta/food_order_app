import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../models/food.dart';
import 'payment_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class CheckoutScreen extends StatefulWidget {
  final Food food;
  final int quantity;
  final Map<String, int> ingredientCounts;

  const CheckoutScreen({
    super.key,
    required this.food,
    required this.quantity,
    required this.ingredientCounts,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _addressController = TextEditingController();
  bool _loadingAddress = false;

  /// ======================
  /// GET CURRENT LOCATION
  /// ======================
  Future<void> _getCurrentLocation() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Geolocation tidak tersedia di Web. Masukkan alamat manual.",
          ),
        ),
      );
      return;
    }

    setState(() => _loadingAddress = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Layanan lokasi mati. Hidupkan GPS untuk menggunakan fitur ini.",
            ),
          ),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Izin lokasi ditolak")));
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Izin lokasi ditolak permanen. Aktifkan di pengaturan.",
            ),
          ),
        );
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        String address =
            "${placemark.street}, ${placemark.subLocality}, ${placemark.locality}";
        setState(() {
          _addressController.text = address;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal mendapatkan lokasi")));
    } finally {
      setState(() => _loadingAddress = false);
    }
  }

  /// ======================
  /// ROUND PRICE
  /// ======================
  int roundUpPrice(double value) {
    return ((value + 999) ~/ 1000) * 1000;
  }

  @override
  Widget build(BuildContext context) {
    final ingredientExtra = widget.food.calculateIngredientExtra(
      widget.ingredientCounts,
    );
    final baseTotal = widget.food.basePrice * widget.quantity;
    final extrasTotal = ingredientExtra * widget.quantity;
    final grandTotal = roundUpPrice(baseTotal + extrasTotal);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Checkout', style: TextStyle(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// MENU SUMMARY
            _SectionCard(
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      widget.food.thumbnail,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.food.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Jumlah: x${widget.quantity}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            /// INGREDIENTS
            _SectionCard(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bahan Tambahan',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    // Daftar bahan tambahan (hanya yang qty > 1)
                    ...[
                      ...widget.ingredientCounts.entries
                          .where((e) => e.value > 1)
                          .map((entry) {
                            final extraQty = entry.value - 1;
                            final price =
                                widget.food.ingredientPrices[entry.key] ?? 0;
                            final total = price * extraQty;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('x$extraQty ${entry.key}'),
                                  Text('+Rp ${roundUpPrice(total.toDouble())}'),
                                ],
                              ),
                            );
                          }),
                      // Jika tidak ada tambahan bahan
                      if (widget.ingredientCounts.values.every((v) => v == 1))
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: SizedBox(
                            width: double.infinity,
                            child: Text(
                              'Tidak ada tambahan bahan',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            /// ADDRESS
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alamat Pengiriman',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Masukkan alamat pengiriman...',
                      suffixIcon: _loadingAddress
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : IconButton(
                              icon: const Icon(Icons.my_location),
                              onPressed: _getCurrentLocation,
                            ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            /// PRICE DETAIL
            _SectionCard(
              child: Column(
                children: [
                  _PriceRow(
                    label: 'Harga Menu',
                    value: roundUpPrice(
                      widget.food.basePrice * widget.quantity,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _PriceRow(
                    label: 'Tambahan Bahan',
                    value: roundUpPrice(extrasTotal),
                  ),
                  const Divider(height: 24),
                  _PriceRow(label: 'Total', value: grandTotal, bold: true),
                ],
              ),
            ),
          ],
        ),
      ),

      /// BOTTOM CTA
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
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () {
            if (_addressController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Harap isi alamat pengiriman')),
              );
              return;
            }
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PaymentScreen(totalAmount: grandTotal),
              ),
            );
          },
          child: Text('Bayar • Rp $grandTotal'),
        ),
      ),
    );
  }
}

/// ======================
/// HELPER WIDGETS
/// ======================
class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final int value;
  final bool bold;
  const _PriceRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 16 : 14,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text('Rp $value', style: style),
      ],
    );
  }
}
