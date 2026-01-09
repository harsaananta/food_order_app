import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(FoodApp());
}

class FoodApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Order App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.orange,
        fontFamily: 'Roboto',
        appBarTheme: AppBarTheme(centerTitle: true, elevation: 0),
      ),
      home: HomeScreen(),
    );
  }
}
