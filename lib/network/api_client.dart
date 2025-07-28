import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import "package:http/http.dart" as http;

import '../helper/app_static.dart';

class ApiClient {
  static const String apiKey = 'ftc_apikey@';

  static const Map<String, String> headers = {
    'X-API-KEY': apiKey,
  };

  static Future<http.Response> get(String url,
      {Map<String, String>? headers}) async {
    try {
      final fullUrl = '${staticData.baseUrl}/$url';
      final response = await http.get(Uri.parse(fullUrl),
          headers: headers ?? ApiClient.headers);

      print("api in use for GET request is $fullUrl");
      debugLog('Response: ${jsonDecode(response.body)}');
      debugLog('Status Code: ${response.statusCode}');
      return response;
    } catch (e) {
      log('Error during GET request: $e');
      throw Exception('Failed to perform GET request');
    }
  }

  static Future<http.Response> post(String url, Map<String, dynamic> body,
      {Map<String, String>? headers}) async {
    try {
      if (staticData.baseUrl.isEmpty) {
        throw Exception(
            'Base URL is not set. staticData.baseUrl is null or empty.');
      }

      final fullUrl = '${staticData.baseUrl}/$url';
      print('api in use for POST request is $fullUrl');

      final response = await http
          .post(Uri.parse(fullUrl),
              body: body, headers: headers ?? ApiClient.headers)
          .timeout(Duration(seconds: 50));

      return response;
    } catch (e) {
      log('Error during POST request: $e');
      throw Exception('Failed to perform POST request');
    }
  }

  static Future<http.Response> multipart(
    String url,
    Map<String, String> body,
    File? file, {
    Map<String, String>? headers,
  }) async {
    try {
      if (staticData.baseUrl.isEmpty) {
        throw Exception(
            'Base URL is not set. staticData.baseUrl is null or empty.');
      }

      final fullUrl = '${staticData.baseUrl}/$url';
      print("api in use for MULTIPART request is $fullUrl");

      final request = http.MultipartRequest('POST', Uri.parse(fullUrl));
      request.fields.addAll(body);
      request.headers.addAll(headers ?? ApiClient.headers);

      if (file != null) {
        request.files
            .add(await http.MultipartFile.fromPath('image', file.path));
        print('file path: ${file.path}');
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugLog('Response: ${jsonDecode(response.body)}');
      debugLog('Status Code: ${response.statusCode}');
      return response;
    } catch (e) {
      log('Error during multipart request: $e');
      print('Error during multipart request: $e');
      throw Exception('Failed to perform multipart request');
    }
  }
}

void debugLog(String message) {
  if (kDebugMode) {
    log(">>>>>>>> $message");
  }
}
