import 'dart:convert';
import 'package:wifi_hotspot_package_manager/Core/constants/api/api_constants.dart';
import 'package:wifi_hotspot_package_manager/Core/network/crud_pipeline.dart';

class LoginDatasource {
  final baseUrl = ApiConstants().baseUrl;
  final apiKey = ApiConstants().apiKey;

  Future<dynamic> login(String phone, String password) async {
    final body = jsonEncode({
      'p_input': {'p_phone': phone, 'p_password': password},
    });

    return await CrudPipeline().perform('login', body, 'post');
  }
}
