import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:wifi_hotspot_package_manager/Core/constants/api/api_constants.dart';

class CrudPipeline {
  final baseUrl = ApiConstants().baseUrl;
  final apiKey = ApiConstants().apiKey;

  Future<dynamic> perform(String endpoint, String? body, String type) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final headers = {'Content-Type': 'application/json', 'apiKey': apiKey};

    try {
      final http.Response response;
      if (type == 'post') {
        response = await http.post(url, headers: headers, body: body);
      } else {
        response = await http.get(url, headers: headers);
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        if (kDebugMode) {
          print('Error: ${response.statusCode} → ${response.body}');
        }
        return response;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Exception: $e');
      }
      return 'Something went wrong. Please Try Again';
    }
  }
}
