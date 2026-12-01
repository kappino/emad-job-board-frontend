import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/company.dart';
import '../services/api_client.dart';

class AuthProvider extends ChangeNotifier {
  static const _tokenKey = 'auth_token';

  final ApiClient _api;
  Company? _company;
  bool _initializing = true;
  bool _manualLogout = false;

  /// true quando un 401 forza la disconnessione (gestito in main.dart).
  bool sessionExpired = false;

  AuthProvider(this._api) {
    _api.onUnauthorized = _handleUnauthorized;
  }

  Company? get company => _company;
  bool get isLoggedIn => _company != null;
  bool get initializing => _initializing;

  /// Ripristina la sessione salvata in SharedPreferences chiamando GET /api/auth/me.
  Future<void> restoreSession() async {
    // TODO [CORE]:
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token != null) {
        _api.token = token;
        try {
          final json = await _api.get('/api/auth/me');
          _company = Company.fromJson((json as Map).cast<String, dynamic>());
        } on ApiException catch (e) {
          if (e.statusCode == 401) {
            await _clearLocal();
          }
        } catch (_) {
          // Mantieni il token salvato in caso di errore di rete temporaneo
        }
      }
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  /// R1: Registra una nuova azienda (senza auto-login, così S1 mostra chiaramente R1 poi R2).
  Future<void> register(String name, String email, String password) async {
    // TODO [CORE]:
    await _api.post(
      '/api/auth/register',
      body: {'name': name, 'email': email, 'password': password},
    );
  }

  /// R2: Login azienda -> salva token su ApiClient + SharedPreferences e aggiorna _company.
  Future<void> login(String email, String password) async {
    // TODO [CORE]:
    final json = await _api.post(
      '/api/auth/login',
      body: {'email': email, 'password': password},
    ) as Map<String, dynamic>;
    final token = json['token'] as String;
    _api.token = token;
    _company = Company.fromJson(
      (json['company'] as Map).cast<String, dynamic>(),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    notifyListeners();
  }

  /// R3: Logout azienda -> revoca token lato server e pulisce stato locale.
  Future<void> logout() async {
    // TODO [CORE]:
    _manualLogout = true;
    try {
      await _api.post('/api/auth/logout');
    } catch (_) {}
    await _clearLocal();
    _manualLogout = false;
  }

  void _handleUnauthorized() {
    if (_company == null || _initializing || _manualLogout) return;
    sessionExpired = true;
    _clearLocal();
  }

  Future<void> _clearLocal() async {
    _api.token = null;
    _company = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
