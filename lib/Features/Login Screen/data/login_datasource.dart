import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:wifi_hotspot_package_manager/Core/constants/api/api_constants.dart';

class LoginDatasource {
  final baseUrl = ApiConstants().baseUrl;
  final apiKey = ApiConstants().apiKey;

  Future<String> login(String phone, String password) async {
    final url = Uri.parse('$baseUrl/login');
    final headers = {'Content-Type': 'application/json', 'apiKey': apiKey};

    final body = jsonEncode({
      'p_input': {'p_phone': phone, 'p_password': password},
    });

    try {
      print('1');
      final response = await http.post(url, headers: headers, body: body);

      print('2');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('3');
        // Your SQL function returns a table: [{"message": "success"}]
        final message = data[0]['message'];
        print(message);
        return message; // "success" or "failed"
      } else {
        if (kDebugMode) {
          print('Error: ${response.statusCode} → ${response.body}');
        }
        return response.body;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Exception: $e');
      }
      return 'An Error Occured';
    }
  }
}
