import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tournament/core/constants.dart';
import 'package:tournament/models/team_model.dart';

class TeamService {
  Future<List<TeamModel>> fetchTeams() async {
    final response = await http.get(Uri.parse('${AppConstants.baseUrl}/api/ipl/teams-2027'));
    if (response.statusCode == 200) {
      final List list = jsonDecode(response.body)['data'];
      return list.map((e) => TeamModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load teams');
    }
  }

  Future<TeamModel> fetchTeamDetails(dynamic id) async {
    final response = await http.get(Uri.parse('${AppConstants.baseUrl}/api/ipl/teams-2027/$id'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'];
      return TeamModel.fromJson(data);
    } else {
      throw Exception('Failed to load team details');
    }
  }

  Future<void> triggerSync() async {
    await http.post(Uri.parse('${AppConstants.baseUrl}/api/ipl/seed-2027'));
  }
}