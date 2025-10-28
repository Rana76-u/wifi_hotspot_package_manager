import 'package:wifi_hotspot_package_manager/Core/network/crud_pipeline.dart';

class PackageGeneratorDatasource {
  Future<dynamic> packageStats() async {
    return await CrudPipeline().perform('get_package_stats', null, 'get');
  }
}
