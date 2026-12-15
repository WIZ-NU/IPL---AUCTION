import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../models/match_model.dart';

class MatchService {
  Future<List<MatchModel>> fetchMatches(String token) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/matches');
    debugPrint('🌐 [GET MATCHES] URL: $url');

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    debugPrint('📥 [FETCH STATUS]: ${response.statusCode}');
    debugPrint('📥 [FETCH BODY]: ${response.body}');

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body)['data'];
      return data.map((e) => MatchModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load matches: ${response.body}');
    }
  }

  Future<void> createMatch(String token, String name, String status) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/matches');
    debugPrint('🌐 [POST MATCH] URL: $url');
    debugPrint('📦 [PAYLOAD]: name: $name, status: $status');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': name, 'status': status}),
    );

    debugPrint('📥 [CREATE STATUS]: ${response.statusCode}');
    debugPrint('📥 [CREATE BODY]: ${response.body}');

    if (response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Failed to create match');
    }
  }

  Future<void> deleteMatch(String token, int id) async {
    final response = await http.delete(
      Uri.parse('${AppConstants.baseUrl}/api/matches/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete match');
    }
  }
}