// Configurazioni generali dell'applicazione e segnaposto per servizi remoti

class AppConfig {
  static const String appName = 'DeskAzienda';
  static const String appVersion = '1.0.0';

  // Endpoint di configurazione remota (Placeholder)
  static const String apiBaseUrl = 'https://CAMBIA-NOME.onrender.com';
  static const String oauthAuthUrl = 'https://auth.deskazienda.example.com/oauth/authorize';
  static const String oauthTokenUrl = 'https://auth.deskazienda.example.com/oauth/token';
  static const String clientId = 'DESK_AZIENDA_CLIENT_ID_PLACEHOLDER';
  static const String redirectUri = 'deskazienda://auth/callback';

  // Chiavi per storage persistente locale
  static const String keyBiometricsEnabled = 'desk_azienda_biometric_pref';
  static const String keyUserToken = 'desk_azienda_user_token';
  static const String keyUserDisplayName = 'desk_azienda_user_name';
  static const String keyApiBaseUrl = 'desk_azienda_api_base_url';
}
