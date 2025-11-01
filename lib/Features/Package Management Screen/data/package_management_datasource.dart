import 'package:wifi_hotspot_package_manager/Core/network/crud_pipeline.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

class PackageManagementDataSource {
  Future<num> fetchPackageCounts(String tab) async {
    final endpoint = 'get_number_of_packages?p_status=${tab.toLowerCase()}';
    final response = await CrudPipeline().perform(endpoint, null, 'get');
    return response[0]['total_count'];
  }

  Future<List<Package>> fetchPackages(String tab) async {
    final endpoint = 'get_${tab.toLowerCase()}_packages?p_limit=10&p_offset=0';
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
          soldBy: tab == 'Sold' ? response[i]['sold_by'] : null,
          soldAt: tab == 'Sold' ? response[i]['sold_at'] : null,
        ),
      );
    }
    return packages;
  }
}
