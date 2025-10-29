import 'dart:convert';

import 'package:wifi_hotspot_package_manager/Core/network/crud_pipeline.dart';
import 'package:wifi_hotspot_package_manager/Core/offline_storage.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/domain/entities/stats.dart';

class PackageGeneratorDatasource {
  Future<List<Stats>> packageStats() async {
    try {
      // fetch response from api
      final response = await CrudPipeline().perform(
        'get_package_stats',
        null,
        'get',
      );

      // convert response to list of stats
      final stats = response
          .map<Stats>(
            (item) => Stats(
              packageType: item['package_type']?.toString() ?? '0',
              price: (item['price'] as num?)?.toStringAsFixed(2) ?? '0.00',
              count: (item['count'] as num?)?.toInt() ?? 0,
            ),
          )
          .toList();
      return stats;
    } catch (e) {
      throw Exception('Failed to load package stats: $e');
    }
  }

  Future<dynamic> generate(String packageType) async {
    String userId = await OfflineStorage().getUserId();

    final body = jsonEncode({
      "p_package_type": packageType,
      "p_sold_by": userId,
    });

    return await CrudPipeline().perform('generate_package', body, 'post');
  }
}
