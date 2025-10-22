import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../../ui/controllers/auth_controller.dart';


class ApiCaller {
  static final Logger _logger = Logger();

  // ---------------- GET ----------------
  static Future<ApiResponse> getRequest({
    required String url,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse(url);
      _logRequest('GET', url);

      // ✅ Default headers (includes token)
      final requestHeaders = {
        'Content-Type': 'application/json',
        'token': AuthController.accessToken ?? '',
        if (headers != null) ...headers,
      };

      final response = await http.get(uri, headers: requestHeaders);
      _logResponse(url, response);

      final int statusCode = response.statusCode;
      final decoded = _tryDecodeJson(response.body);

      if (statusCode >= 200 && statusCode < 300) {
        // ✅ SUCCESS
        return ApiResponse(
          isSuccess: true,
          responseCode: statusCode,
          responseData: decoded,
        );
      } else {
        // ❌ FAILED
        final String? message = _extractErrorMessage(decoded);
        return ApiResponse(
          isSuccess: false,
          responseCode: statusCode,
          responseData: decoded,
          errorMessage: message ?? 'Something went wrong',
        );
      }
    } catch (e) {
      _logger.e('GET Error: $e');
      return ApiResponse(
        isSuccess: false,
        responseCode: -1,
        responseData: null,
        errorMessage: e.toString(),
      );
    }
  }

  // ---------------- POST ----------------
  static Future<ApiResponse> postRequest({
    required String url,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse(url);
      _logRequest('POST', url, body: body);

      // ✅ Default headers (includes token)
      final requestHeaders = {
        'Content-Type': 'application/json',
        'token': AuthController.accessToken ?? '',
        if (headers != null) ...headers,
      };

      final response = await http.post(
        uri,
        headers: requestHeaders,
        body: body != null ? jsonEncode(body) : null,
      );

      _logResponse(url, response);

      final int statusCode = response.statusCode;
      final decoded = _tryDecodeJson(response.body);

      if (statusCode >= 200 && statusCode < 300) {
        // ✅ SUCCESS
        return ApiResponse(
          isSuccess: true,
          responseCode: statusCode,
          responseData: decoded,
        );
      } else {
        // ❌ FAILED
        final String? message = _extractErrorMessage(decoded);
        return ApiResponse(
          isSuccess: false,
          responseCode: statusCode,
          responseData: decoded,
          errorMessage: message ?? 'Something went wrong',
        );
      }
    } catch (e) {
      _logger.e('POST Error: $e');
      return ApiResponse(
        isSuccess: false,
        responseCode: -1,
        responseData: null,
        errorMessage: e.toString(),
      );
    }
  }

  // ---------------- Helpers ----------------
  static dynamic _tryDecodeJson(String body) {
    try {
      return jsonDecode(body);
    } catch (_) {
      return body; // if plain text or HTML
    }
  }

  /// Extracts readable error message from common API structures
  static String? _extractErrorMessage(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      if (decoded['data'] != null) return decoded['data'].toString();
      if (decoded['message'] != null) return decoded['message'].toString();
      if (decoded['error'] != null) return decoded['error'].toString();
    }
    return null;
  }

  static void _logRequest(
      String method,
      String url, {
        Map<String, dynamic>? body,
      }) {
    _logger.i(
      '[$method] $url\n'
          'Request Body: ${body != null ? jsonEncode(body) : 'No body'}',
    );
  }

  static void _logResponse(String url, http.Response response) {
    _logger.i(
      'URL => $url\n'
          'Status Code: ${response.statusCode}\n'
          'Response: ${response.body}',
    );
  }
}

// ---------------- Model ----------------
class ApiResponse {
  final bool isSuccess;
  final int responseCode;
  final dynamic responseData;
  final String? errorMessage;

  const ApiResponse({
    required this.isSuccess,
    required this.responseCode,
    required this.responseData,
    this.errorMessage = 'Something went wrong',
  });
}
