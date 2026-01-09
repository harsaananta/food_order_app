import 'package:flutter/material.dart';
import 'track_order_screen.dart';

class OrderProcessedScreen extends StatelessWidget {
  const OrderProcessedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long,
                  size: 48,
                  color: Colors.green,
                ),
              ),

              const SizedBox(height: 24),

              // Title
              const Text(
                'Pesanan Diproses',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              // Description
              const Text(
                'Pesanan kamu telah diterima oleh restoran dan sedang diproses. '
                'Kamu bisa melacak status pesanan secara real-time.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, height: 1.4),
              ),

              const SizedBox(height: 32),

              // CTA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TrackOrderScreen(),
                      ),
                    );
                  },
                  child: const Text('Lacak Pesanan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
