import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/match_service.dart';

class MatchViewModel extends ChangeNotifier {
  final MatchService _matchService = MatchService();

  List<MatchModel> _matches = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MatchModel> get matches => _matches;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadMatches(String token) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _matches = await _matchService.fetchMatches(token);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMatch(String token, String name, String status) async {
    try {
      await _matchService.createMatch(token, name, status);
      await loadMatches(token);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> removeMatch(String token, int id) async {
    try {
      await _matchService.deleteMatch(token, id);
      _matches.removeWhere((item) => item.id == id);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}