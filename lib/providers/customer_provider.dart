import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/customer_model.dart';
import '../utils/constants.dart';

class CustomerProvider with ChangeNotifier {
  List<Customer> _customers = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _page = 1;
  final int _pageSize = 20;
  String _errorMessage = '';

  List<Customer> get customers => _customers;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String get errorMessage => _errorMessage;

  Future<void> fetchCustomers(String token, {bool isRefresh = false}) async {
    if (_isLoading) return;

    if (isRefresh) {
      _page = 1;
      _customers = [];
      _hasMore = true;
      _errorMessage = '';
      notifyListeners(); 
    }

    if (!_hasMore) return;

    _isLoading = true;

    final url = Uri.parse(
        "${ApiConstants.baseLink}${ApiConstants.customerList}?searchquery=&pageNo=$_page&pageSize=$_pageSize&SortyBy=Balance");

    print("Fetching URL: $url");

    try {
      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token", 
          "Content-Type": "application/json",
        },
      );

      print("Response Status: ${response.statusCode}"); 
      print("Response Body: ${response.body}");         

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        List<dynamic> customerListJson = [];

        if (data is List) {
          customerListJson = data;
        } else if (data is Map<String, dynamic>) {
          if (data.containsKey('Data')) {
            customerListJson = data['Data'] ?? [];
          } else if (data.containsKey('List')) {
             customerListJson = data['List'] ?? [];
          } else {
            for (var value in data.values) {
              if (value is List) {
                customerListJson = value;
                break;
              }
            }
          }
        }

        if (customerListJson.isEmpty) {
          if (_page == 1) {
             _hasMore = false; 
          } else {
             _hasMore = false; 
          }
        } else {
          final newCustomers = customerListJson
              .map((json) => Customer.fromJson(json))
              .toList();
          
          _customers.addAll(newCustomers);
          _page++;
          
          if (newCustomers.length < _pageSize) {
            _hasMore = false;
          }
        }
      } else if (response.statusCode == 401) {
        _errorMessage = "Session Expired. Please Login Again.";
      } else {
        _errorMessage = "Failed to load data. Status: ${response.statusCode}";
      }
    } catch (e) {
      print("Error fetching customers: $e");
      _errorMessage = "Error: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}