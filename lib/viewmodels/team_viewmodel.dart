import 'package:flutter/material.dart';
import 'package:tournament/models/team_model.dart';

import '../services/team_service.dart';

class TeamViewModel extends ChangeNotifier {
  final TeamService _teamService = TeamService();

  List<TeamModel> _teams = [];
  TeamModel? _selectedTeam;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters for UI consumption
  List<TeamModel> get teams => _teams;
  TeamModel? get selectedTeam => _selectedTeam;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// 1. Load all IPL teams from MongoDB
  Future<void> loadTeams() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _teams = await _teamService.fetchTeams();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('❌ [TeamViewModel] Error loading teams: $_errorMessage');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 2. Load detailed squad & coaches for a specific team by ID
  Future<void> loadTeamDetails(dynamic id) async {
    _isLoading = true;
    _selectedTeam = null;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedTeam = await _teamService.fetchTeamDetails(id);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('❌ [TeamViewModel] Error loading team details: $_errorMessage');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 3. Trigger live scraper sync from iplt20.com and refresh data
  Future<void> syncFromWeb() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _teamService.triggerSync();
      _teams = await _teamService.fetchTeams();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('❌ [TeamViewModel] Error syncing from web: $_errorMessage');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}