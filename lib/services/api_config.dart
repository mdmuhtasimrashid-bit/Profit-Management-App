class ApiConfig {
  // Base URL for the API server
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:4000/api',
  );

  // API Endpoints
  static const String products = '$baseUrl/products';
  static const String orders = '$baseUrl/orders';
  static const String employees = '$baseUrl/employees';

  // Timeout duration
  static const Duration timeout = Duration(seconds: 10);
}
