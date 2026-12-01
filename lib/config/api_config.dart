/// Configurazione di rete.
/// Per puntare a Proxmox (HTTPS) o a un IP locale:
/// flutter run --dart-define=API_BASE_URL=https://jobs.tuodominio.it
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const Duration timeout = Duration(seconds: 15);
}
