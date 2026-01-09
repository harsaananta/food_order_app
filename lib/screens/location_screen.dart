  import 'package:flutter/material.dart';
import '../services/location_service.dart';

class LocationScreen extends StatelessWidget {
  final LocationService locationService = LocationService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lokasi Saya')),
      body: FutureBuilder(
        future: locationService.getCurrentLocation(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Gagal mendapatkan lokasi'));
          }

          final position = snapshot.data;
          return Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on, size: 80, color: Colors.orange),
                SizedBox(height: 24),
                Text(
                  'Lokasi Anda',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),
                Text('Latitude: ${position?.latitude}'),
                Text('Longitude: ${position?.longitude}'),
              ],
            ),
          );
        },
      ),
    );
  }
}
