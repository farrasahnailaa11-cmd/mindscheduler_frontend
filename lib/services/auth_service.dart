import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _api = ApiService.instance;

  // ── Save token ──
  Future<void> _saveToken(String token, Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('user_id', user['id'] as String);
    await prefs.setString('user_name', user['name'] as String);
    await prefs.setString('user_email', user['email'] as String);
  }

  // ── Login ──
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _api.post('/auth/login', {'email': email, 'password': password});
    final data = res['data'] as Map<String, dynamic>;
    await _saveToken(data['token'] as String, data['user'] as Map<String, dynamic>);
    return data['user'] as Map<String, dynamic>;
  }

  // ── Register ──
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final res = await _api.post('/auth/register', {'name': name, 'email': email, 'password': password});
    final data = res['data'] as Map<String, dynamic>;
    await _saveToken(data['token'] as String, data['user'] as Map<String, dynamic>);
    return data['user'] as Map<String, dynamic>;
  }

  // ── Logout ──
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
  }

  // ── Check if logged in ──
  Future<bool> get isLoggedIn async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') != null;
  }

  // ── Get current user info ──
  Future<Map<String, String?>> get currentUser async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs.getString('user_id'),
      'name': prefs.getString('user_name'),
      'email': prefs.getString('user_email'),
    };
  }
}
