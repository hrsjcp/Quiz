class ApiConstants {
  ApiConstants._();

  static const bool userServer = true; // Set to true to use the server IP, false for local IP.
  static const String localIp = 'http://10.166.14.158:8080/quiz_api/api/v1';
  static const String serverIp = "http://132.226.188.140/api/v1";

  static const String baseUrl = userServer ? serverIp : localIp;

}