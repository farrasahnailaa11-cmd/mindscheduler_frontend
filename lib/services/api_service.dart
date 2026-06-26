import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ─── Ganti sesuai cara kamu run: ───────────────────────────────
// • Android Emulator  → http://10.0.2.2:3000/api
// • HP Android (WiFi) → http://10.127.29.45:3000/api   ← IP komputermu
// • Web / Desktop     → http://localhost:3000/api
// ───────────────────────────────────────────────────────────────
const String kBaseUrl = 'http://10.127.29.45:3000/api'; // ← HP ANDROID (WiFi)

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  // ── Get stored JWT token ──
  Future<String?> get _token async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // ── Build headers ──
  Future<Map<String, String>> get _headers async {
    final token = await _token;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── GET ──
  Future<Map<String, dynamic>> get(String path) async {
    final res = await http.get(
      Uri.parse('$kBaseUrl$path'),
      headers: await _headers,
    );
    return _handleResponse(res);
  }

  // ── POST ──
  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$kBaseUrl$path'),
      headers: await _headers,
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  // ── PUT ──
  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$kBaseUrl$path'),
      headers: await _headers,
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  // ── DELETE ──
  Future<Map<String, dynamic>> delete(String path) async {
    final res = await http.delete(
      Uri.parse('$kBaseUrl$path'),
      headers: await _headers,
    );
    return _handleResponse(res);
  }

  // ── Handle Response ──
  Map<String, dynamic> _handleResponse(http.Response res) {
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return body;
    }
    throw ApiException(
      body['message'] ?? 'Terjadi kesalahan',
      statusCode: res.statusCode,
    );
  }
}
