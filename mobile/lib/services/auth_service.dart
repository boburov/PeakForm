import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/auth_user.dart';

/// Auth natijasi: token + foydalanuvchi
class AuthResult {
  final String accessToken;
  final AuthUser user;
  AuthResult({required this.accessToken, required this.user});
}

/// Xatolikni foydalanuvchiga ko'rsatish uchun oddiy exception
class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class AuthService {
  static const _tokenKey = 'access_token';
  bool _googleInitialized = false;

  /// Saqlangan tokenni o'qish
  Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Google bilan kirilmagan bo'lsa e'tibor bermaymiz
    }
  }

  // ── Email/parol ──────────────────────────────────────────────

  Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
  }) async {
    return _postAuth('/auth/register', {
      'username': username,
      'email': email,
      'password': password,
    });
  }

  Future<AuthResult> login({
    required String login,
    required String password,
  }) async {
    return _postAuth('/auth/login', {
      'login': login,
      'password': password,
    });
  }

  // ── Google ───────────────────────────────────────────────────

  Future<AuthResult> loginWithGoogle() async {
    final signIn = GoogleSignIn.instance;

    if (!_googleInitialized) {
      await signIn.initialize(
        serverClientId: AppConfig.googleServerClientId,
      );
      _googleInitialized = true;
    }

    if (!signIn.supportsAuthenticate()) {
      throw AuthException('Bu platformada Google bilan kirish qo\'llab-quvvatlanmaydi');
    }

    GoogleSignInAccount account;
    try {
      account = await signIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw AuthException('Kirish bekor qilindi');
      }
      throw AuthException('Google xatosi: ${e.description ?? e.code.name}');
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw AuthException(
        'idToken olinmadi. Google Cloud Console sozlamalarini tekshiring.',
      );
    }

    return _postAuth('/auth/google', {'idToken': idToken});
  }

  // ── Joriy foydalanuvchi ──────────────────────────────────────

  Future<AuthUser?> fetchMe() async {
    final token = await readToken();
    if (token == null) return null;

    final res = await http.get(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/me'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode == 200) {
      return AuthUser.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    // Token eskirgan yoki yaroqsiz
    await logout();
    return null;
  }

  /// Onboarding: bo'y/vazn/yosh saqlash → yangilangan foydalanuvchi
  Future<AuthUser> updateProfile({
    required double heightCm,
    required double weightKg,
    required int age,
  }) async {
    final token = await readToken();
    if (token == null) throw AuthException('Avval tizimga kiring');

    late http.Response res;
    try {
      res = await http.patch(
        Uri.parse('${AppConfig.apiBaseUrl}/users/me/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'heightCm': heightCm,
          'weightKg': weightKg,
          'age': age,
        }),
      );
    } catch (_) {
      throw AuthException('Serverga ulanib bo\'lmadi');
    }

    final data = _tryDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300 && data != null) {
      return AuthUser.fromJson(data);
    }
    throw AuthException(_extractMessage(data) ?? 'Profilni saqlashda xatolik');
  }

  // ── Ichki yordamchi ──────────────────────────────────────────

  Future<AuthResult> _postAuth(String path, Map<String, dynamic> body) async {
    late http.Response res;
    try {
      res = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
    } catch (_) {
      throw AuthException('Serverga ulanib bo\'lmadi. Internet va manzilni tekshiring.');
    }

    final data = _tryDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final token = data?['accessToken'] as String?;
      final userJson = data?['user'] as Map<String, dynamic>?;
      if (token == null || userJson == null) {
        throw AuthException('Serverdan noto\'g\'ri javob keldi');
      }
      await _saveToken(token);
      return AuthResult(accessToken: token, user: AuthUser.fromJson(userJson));
    }

    throw AuthException(_extractMessage(data) ?? 'Xatolik yuz berdi (${res.statusCode})');
  }

  Map<String, dynamic>? _tryDecode(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  String? _extractMessage(Map<String, dynamic>? data) {
    final msg = data?['message'];
    if (msg is String) return msg;
    if (msg is List && msg.isNotEmpty) return msg.first.toString();
    return null;
  }
}
