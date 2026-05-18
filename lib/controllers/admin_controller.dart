import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_controller.dart'; // Import để tái sử dụng UserModel

class AdminController extends ChangeNotifier {
  final String baseUrl = 'http://127.0.0.1:8000/api/admin';
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // 1. Lấy danh sách toàn bộ User
  Future<List<UserModel>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token'
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> usersJson = data['data'];
        return usersJson.map((json) => UserModel.fromJson(json)).toList();
      }
    } catch (e) {
      print("Lỗi lấy danh sách user: $e");
    }
    return [];
  }

  // 2. Kích hoạt/Khóa VIP cho User
  Future<bool> updateUserPlan(int userId, String plan, String? expiresAt) async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/$userId/plan'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: json.encode({
          'subscription_plan': plan,
          'expires_at': expiresAt,
        }),
      );

      _isLoading = false;
      notifyListeners();
      return response.statusCode == 200;
    } catch (e) {
      print("Lỗi cập nhật gói: $e");
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}