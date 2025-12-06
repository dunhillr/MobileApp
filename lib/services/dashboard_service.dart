import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';
import '../models/dashboard_data.dart'; // Ensure this matches the file name created earlier
import 'auth_service.dart';

class DashboardService {
  final AuthService _authService = AuthService();

  // Fetch all dashboard analytics (Charts, Cards, Recommendations)
  Future<DashboardData?> getDashboardSummary() async {
    final token = await _authService.getToken();
    if (token == null) return null;

    final url = Uri.parse('${ApiConfig.baseUrl}/dashboard/summary');
    
    try {
      final response = await http.get(
        url,
        headers: {
          ...ApiConfig.headers,
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return DashboardData.fromJson(data);
      } else {
        print('Dashboard API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Connection Error: $e');
    }
    return null;
  }

  // Fetch AI Advice
  Future<String?> askAi({String lang = 'en'}) async {
    final token = await _authService.getToken();
    if (token == null) return "Not authenticated";

    final url = Uri.parse('${ApiConfig.baseUrl}/dashboard/ask-ai');

    try {
      final response = await http.post(
        url,
        headers: {
          ...ApiConfig.headers,
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'lang': lang}),
      );

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return data['message']; // The advice text from Ollama
      } else {
        return "AI Error: ${data['message'] ?? 'Unknown error'}";
      }
    } catch (e) {
      return "Connection failed: $e";
    }
  }
}