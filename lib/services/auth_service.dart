import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import 'api_client.dart';

// Servizio per la sessione sul server e l'accesso rapido con biometria
class AuthService extends ChangeNotifier {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isAuthenticated = false;
  bool _isBiometricsAvailable = false;
  bool _biometricsEnabled = false;
  bool _hasSavedSession = false;
  String _currentUserName = 'Utente';

  bool get isAuthenticated => _isAuthenticated;
  bool get isBiometricsAvailable => _isBiometricsAvailable;
  bool get biometricsEnabled => _biometricsEnabled;
  bool get hasSavedSession => _hasSavedSession;
  String get currentUserName => _currentUserName;

  AuthService() {
    _initAuth();
  }

  Future<void> _initAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _biometricsEnabled = prefs.getBool(AppConfig.keyBiometricsEnabled) ?? false;
    _currentUserName = prefs.getString(AppConfig.keyUserDisplayName) ?? 'Utente';
    _hasSavedSession = prefs.getString(AppConfig.keyUserToken) != null;

    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      _isBiometricsAvailable = canCheck && isDeviceSupported;
    } catch (e) {
      _isBiometricsAvailable = false;
    }
    notifyListeners();
  }

  /// Accesso con nome utente e password sul tuo server. Lancia [ApiException] se fallisce.
  Future<void> login(String username, String password) async {
    final data = await Api.request(
      'POST',
      '/auth/login',
      body: {'username': username, 'password': password},
      auth: false,
    ) as Map<String, dynamic>;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.keyUserToken, data['token'] as String);
    _currentUserName = (data['name'] as String?) ?? username;
    await prefs.setString(AppConfig.keyUserDisplayName, _currentUserName);
    _hasSavedSession = true;
    _isAuthenticated = true;
    notifyListeners();
  }

  // Accesso rapido: sblocca la sessione gia salvata con impronta o volto
  Future<bool> authenticateWithBiometrics() async {
    if (!_isBiometricsAvailable || !_hasSavedSession) return false;

    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Accedi al fascicolo aziendale con i dati biometrici',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (authenticated) {
        _isAuthenticated = true;
        notifyListeners();
      }
      return authenticated;
    } catch (e) {
      return false;
    }
  }

  Future<void> toggleBiometrics(bool enable) async {
    final prefs = await SharedPreferences.getInstance();
    _biometricsEnabled = enable;
    await prefs.setBool(AppConfig.keyBiometricsEnabled, enable);
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConfig.keyUserToken);
    _hasSavedSession = false;
    _isAuthenticated = false;
    notifyListeners();
  }
}
