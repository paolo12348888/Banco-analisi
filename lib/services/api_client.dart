import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

class ApiException implements Exception {
  final String message;
  final int? status;

  ApiException(this.message, [this.status]);

  @override
  String toString() => message;
}

// Client minimo per parlare con il backend (token e indirizzo salvati sul telefono)
class Api {
  static Future<String> baseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = (prefs.getString(AppConfig.keyApiBaseUrl) ?? '').trim();
    final url = saved.isEmpty ? AppConfig.apiBaseUrl : saved;
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.keyApiBaseUrl, url.trim());
  }

  /// Restituisce il JSON decodificato. In caso di errore lancia [ApiException].
  static Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final uri = Uri.parse('${await baseUrl()}$path');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final token = prefs.getString(AppConfig.keyUserToken);
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    try {
      // Il piano gratuito di Render puo impiegare circa un minuto a svegliarsi.
      const wait = Duration(seconds: 75);
      final http.Response res = method == 'POST'
          ? await http.post(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(wait)
          : await http.get(uri, headers: headers).timeout(wait);
      final decoded = res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode >= 200 && res.statusCode < 300) return decoded;
      final detail = (decoded is Map && decoded['detail'] is String)
          ? decoded['detail'] as String
          : 'Errore del server (${res.statusCode})';
      throw ApiException(detail, res.statusCode);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Server non raggiungibile. Controlla l\'indirizzo e, se è su Render gratuito, riprova tra un minuto.',
      );
    }
  }
}
