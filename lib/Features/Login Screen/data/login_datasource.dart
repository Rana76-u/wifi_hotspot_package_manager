import 'dart:convert';
import 'package:wifi_hotspot_package_manager/Core/network/crud_pipeline.dart';

class LoginDatasource {
  Future<dynamic> login(String phone, String password) async {
    final body = jsonEncode({
      'p_input': {'p_phone': phone, 'p_password': password},
    });

    return await CrudPipeline().perform('login', body, 'post');
  }
}
