import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _baseUrl = 'http://10.0.0.33:8080/api/v1';

  static Future<String?> login(String username) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);
        return null; // Success
      }
    }
    return 'Failed to login';
  }

  static Future<List<dynamic>> getFilms() async {
    final response = await http.get(Uri.parse('$_baseUrl/films'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load films');
    }
  }

  static Future<String?> createFilm(String name, int rating) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');

    if (token == null) {
      return 'You must be logged in to add a film.';
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/films'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': name, 'rating': rating}),
    );

    if (response.statusCode == 201) {
      return null; // Success
    } else {
      final errorData = jsonDecode(response.body);
      return errorData['error'] ?? 'Failed to create film.';
    }
  }

  // NEW: Method to update a film's rating
  static Future<String?> updateFilm(String filmId, int newRating) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');

    if (token == null) {
      return 'You must be logged in to update a film.';
    }

    final response = await http.put(
      Uri.parse('$_baseUrl/films/$filmId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'rating': newRating}),
    );

    if (response.statusCode == 200) {
      return null; // Success
    } else {
      final errorData = jsonDecode(response.body);
      return errorData['error'] ?? 'Failed to update film.';
    }
  }
}