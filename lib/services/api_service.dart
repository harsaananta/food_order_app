import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food.dart';

class ApiService {
  Future<List<Food>> fetchFoods() async {
    final response = await http.get(
      Uri.parse('https://www.themealdb.com/api/json/v1/1/search.php?s=chicken'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List meals = data['meals'];
      return meals.map((e) => Food.fromJson(e)).toList();
    } else {
      throw Exception('Gagal mengambil data makanan');
    }
  }
}
