import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class ApiService {
  final String _baseUrl = "https://accesscontrolone.com/shoplistv2/api";

  // Registers a new user
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_full_name': fullName,
        'user_email': email,
        'user_password': password,
      }),
    );
    return response.statusCode == 201;
  }

  // Logs in a user and stores their session data
  Future<bool> login({required String email, required String password}) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/loginapp'), // Assuming this is the login endpoint
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_email': email, 'user_password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      // Assumes API returns a 'token' and a 'user' object with an 'id'
      await prefs.setString('token', data['token']);
      await prefs.setInt('userId', data['user']['id']);
      return true;
    }
    return false;
  }

  // Fetches a list of all registered users
  Future<List<User>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.get(
      Uri.parse('$_baseUrl/users'), // Assuming this endpoint lists users
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> usersJson = jsonDecode(response.body);
      return usersJson.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }
}