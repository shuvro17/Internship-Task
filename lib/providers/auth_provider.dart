import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class AuthProvider with ChangeNotifier {
  String? _token;

  bool _isLoading = false;

  String? _errorMessage;

  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _token != null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final url = Uri.parse(
      "${ApiConstants.baseLink}${ApiConstants.login}?UserName=$email&Password=$password&ComId=1",
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map<String, dynamic> && data.containsKey('Token')) {
          _token = data['Token'];

          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage = "Login successful, but Token was missing.";
        }
      } else {
        _errorMessage =
            "Invalid Credentials or Server Error (Status: ${response.statusCode})";
      }
    } catch (e) {
      _errorMessage = "Connection failed: $e";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void logout() {
    _token = null;
    _errorMessage = null;
    notifyListeners();
  }
}
