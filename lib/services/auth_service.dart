import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/constants.dart';

class AuthService {
  Future<Map<String, dynamic>> signup(String name, String email, String password) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api//auth/signup');
    debugPrint('🌐 [HTTP POST] Request to: $url');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );

      debugPrint('📥 [HTTP STATUS]: ${response.statusCode}');
      debugPrint('📥 [HTTP RESPONSE BODY]: ${response.body}');

      return _processResponse(response);
    } catch (e) {
      debugPrint('💥 [NETWORK/HTTP ERROR]: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/auth/login');
    debugPrint('🌐 [HTTP POST] Request to: $url');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      debugPrint('📥 [HTTP STATUS]: ${response.statusCode}');
      debugPrint('📥 [HTTP RESPONSE BODY]: ${response.body}');

      return _processResponse(response);
    } catch (e) {
      debugPrint('💥 [NETWORK/HTTP ERROR]: $e');
      rethrow;
    }
  }

  Map<String, dynamic> _processResponse(http.Response response) {
    final data = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      throw Exception(data['error'] ?? 'Authentication failed');
    }
  }
}