import 'dart:convert';

import 'package:wifi_hotspot_package_manager/Core/network/crud_pipeline.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

class PackageManagementDataSource {
  Future<num> fetchPackageCounts(String tab) async {
    final endpoint = 'get_number_of_packages?p_status=${tab.toLowerCase()}';
    final response = await CrudPipeline().perform(endpoint, null, 'get');
    return response[0]['total_count'];
  }

  Future<List<Package>> fetchPackages(String tab, int limit, int offset) async {
    final endpoint =
        'get_${tab.toLowerCase()}_packages?p_limit=$limit&p_offset=$offset';
    final response = await CrudPipeline().perform(endpoint, null, 'get');

    List<Package> packages = [];
    for (int i = 0; i < response.length; i++) {
      packages.add(
        Package(
          id: response[i]['id'],
          name: response[i]['name'],
          code: response[i]['code'],
          activeTime: response[i]['active_time'],
          validity: response[i]['validity'],
          loginLink: response[i]['login_link'],
          price: response[i]['price'],
          soldById: tab == 'Sold' ? response[i]['sold_by'] : null,
          soldByName: tab == 'Sold' ? response[i]['sold_by_name'] : null,
          soldAt: tab == 'Sold' ? response[i]['sold_at'] : null,
        ),
      );
    }
    return packages;
  }

  Future<dynamic> addPackage(Package package) async {
    final endpoint = 'add_package';
    final body = jsonEncode({
      "p_name": package.name,
      "p_code": package.code,
      "p_active_time": package.activeTime,
      "p_validity": package.validity,
      "p_price": package.price,
      "p_package_type": package.activeTime,
      "p_login_link": package.loginLink,
    });

    return await CrudPipeline().perform(endpoint, body, 'post');
  }

  Future<dynamic> updatePackage(Package package) async {
    final endpoint = 'update_package';
    final body = jsonEncode({
      "p_id": package.id,
      "p_name": package.name,
      "p_code": package.code,
      "p_active_time": package.activeTime,
      "p_validity": package.validity,
      "p_price": package.price,
      "p_package_type": package.activeTime,
      "p_login_link": package.loginLink,
    });

    return await CrudPipeline().perform(endpoint, body, 'post');
  }

  Future<dynamic> deletePackage(String id) async {
    final endpoint = 'delete_package';
    final body = jsonEncode({"p_package_id": id});
    return await CrudPipeline().perform(endpoint, body, 'post');
  }

  Future<dynamic> restorePackage(String id) async {
    final endpoint = 'restore_package';
    final body = jsonEncode({"p_package_id": id});
    return await CrudPipeline().perform(endpoint, body, 'post');
  }
}
