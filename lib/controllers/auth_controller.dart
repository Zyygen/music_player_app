import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ==========================================
// MÔ HÌNH DỮ LIỆU USER
// ==========================================
class UserModel {
  final int id;
  final String name;
  final String email;
  final int role;
  final String plan;
  final String? pendingPlan;
  final bool isPremium;
  final String? expiresAt;
  final String? updatedAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.plan,
    this.pendingPlan,
    required this.isPremium,
    this.expiresAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'] ?? 0,
      plan: json['subscription_plan'] ?? 'none',
      pendingPlan: json['pending_plan'],
      isPremium: json['is_premium'] ?? false,
      expiresAt: json['subscription_expires_at'],
      updatedAt: json['updated_at'],
    );
  }
}

// ==========================================
// BỘ ĐIỀU KHIỂN AUTHENTICATION
// ==========================================
class AuthController extends ChangeNotifier {
  // Điền IP Backend của bạn
  final String baseUrl = 'http://127.0.0.1:8000/api';

  UserModel? _currentUser;
  String? _token;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;

  AuthController() {
    _loadUserFromStorage(); // Tự động kiểm tra xem đã login chưa khi mở app
  }

  // 1. Tự động đăng nhập nếu có Token trong máy
  Future<void> _loadUserFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');

    if (_token != null) {
      final userData = prefs.getString('user_data');
      if (userData != null) {
        _currentUser = UserModel.fromJson(json.decode(userData));
      }
    }
    notifyListeners();
  }

  // 2. Gọi API Đăng nhập
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _token = data['access_token'];
        _currentUser = UserModel.fromJson(data['user']);

        // Lưu vào bộ nhớ máy
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        await prefs.setString('user_data', json.encode(data['user']));

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print("Lỗi kết nối: $e");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // 3. Gọi API Đăng ký
  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'name': name, 'email': email, 'password': password}),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        _token = data['access_token'];
        _currentUser = UserModel.fromJson(data['user']);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        await prefs.setString('user_data', json.encode(data['user']));

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        print("Lỗi từ server: ${response.body}");
      }
    } catch (e) {
      print("Lỗi kết nối mạng: $e");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // 4. Đăng xuất
  Future<void> logout() async {
    if (_token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_token'
          },
        );
      } catch (e) {
        print("Lỗi logout API: $e");
      }
    }

    // Xóa sạch ở local
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    notifyListeners();
  }

  // 5. Gọi API Nâng cấp gói cước (Dùng khi auto-upgrade, giữ lại dự phòng)
  Future<bool> upgradePlan(String plan) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/subscribe'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token'
        },
        body: json.encode({'plan': plan}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        _currentUser = UserModel.fromJson(data['user']);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', json.encode(data['user']));

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print("Lỗi nâng cấp gói cước: $e");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // 6. Gửi yêu cầu chờ Admin duyệt
  Future<bool> requestUpgrade(String plan) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/subscribe/request'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token'
        },
        body: json.encode({'plan': plan}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print("Lỗi gửi yêu cầu: $e");
      return false;
    }
  }
}