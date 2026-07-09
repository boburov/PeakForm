import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/stats.dart';
import 'auth_service.dart';

/// Kunlik statistika bilan ishlash (steps/water/sleep + grafik).
class StatsService {
  final _auth = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _auth.readToken();
    if (token == null) throw AuthException('Avval tizimga kiring');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path) => Uri.parse('${AppConfig.apiBaseUrl}$path');

  Future<TodayStats> today() async {
    final res = await http.get(_uri('/stats/today'), headers: await _headers());
    return TodayStats.fromJson(_decode(res));
  }

  Future<List<DayStat>> week() async {
    final res = await http.get(_uri('/stats/week'), headers: await _headers());
    final list = jsonDecode(res.body) as List;
    return list
        .map((e) => DayStat.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// mode: 'add' (qo'lda qo'shish) yoki 'set' (sensor kunlik jami)
  Future<TodayStats> addSteps(int value, {String mode = 'add'}) async {
    final res = await http.post(
      _uri('/stats/steps'),
      headers: await _headers(),
      body: jsonEncode({'value': value, 'mode': mode}),
    );
    return TodayStats.fromJson(_decode(res));
  }

  Future<TodayStats> setSleep(int minutes) async {
    final res = await http.post(
      _uri('/stats/sleep'),
      headers: await _headers(),
      body: jsonEncode({'minutes': minutes}),
    );
    return TodayStats.fromJson(_decode(res));
  }

  Map<String, dynamic> _decode(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw AuthException('Ma\'lumotni olishda xatolik (${res.statusCode})');
  }
}
