class AppConstants {
  // static const String baseUrl = 'http://10.0.2.2:8080/api/v1';
  static const String baseUrl = 'http://localhost:8080/api/v1';

  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String refreshTokenEndpoint = '/auth/refresh-token';
  static const String meEndpoint = '/auth/me';
  static const String logoutEndpoint = '/auth/logout';
  static const String changePasswordEndpoint = '/auth/change-password';
  static const String booksEndpoint = '/books';
  static const String tokenKey = 'access_token';
}
