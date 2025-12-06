import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api.dart';
import '../models/user.dart';

class AuthService {
  // Register
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/register');
    try {
      final response = await http.post(
        url,
        headers: ApiConfig.headers,
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': password, // Laravel usually requires this
        }),
      );
      return _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/login');
    try {
      final response = await http.post(
        url,
        headers: ApiConfig.headers,
        body: jsonEncode({'email': email, 'password': password}),
      );
      
      final data = _processResponse(response);
      
      if (data['success'] == true && data['data'] != null) {
        // Save token immediately upon successful login
        User user = User.fromJson(data['data']);
        if (user.token != null) {
          await saveToken(user.token!);
        }
      }
      return data;
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Optional: Call API logout endpoint here
    await prefs.remove('auth_token');
  }

  // Get Profile (Test Protected Route)
  Future<User?> getProfile() async {
    final token = await getToken();
    if (token == null) return null;

    final url = Uri.parse('${ApiConfig.baseUrl}/user');
    try {
      final response = await http.get(
        url,
        headers: {
          ...ApiConfig.headers,
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // Assuming /user returns just the user object
        return User.fromJson({'user': jsonDecode(response.body)}); 
      }
    } catch (e) {
      print("Error fetching profile: $e");
    }
    return null;
  }

  // Utilities
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Map<String, dynamic> _processResponse(http.Response response) {
    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return {'success': true, 'data': body};
    } else {
      return {'success': false, 'message': body['message'] ?? 'An error occurred'};
    }
  }
}