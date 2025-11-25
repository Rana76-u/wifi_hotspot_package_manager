import 'dart:convert';

import 'package:wifi_hotspot_package_manager/Core/network/crud_pipeline.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/agent.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/sale_summary.dart';

class AgentDatasource {
  Future<SaleSummary> fetchSaleSummary(String period, String agentId) async {
    String endpoint;
    if (period == 'Today') {
      endpoint = 'get_today_sale_summary_of_an_agent?p_id=$agentId';
    } else if (period == 'This Week') {
      endpoint = 'get_weekly_sale_summary_of_an_agent?p_id=$agentId';
    } else {
      endpoint = 'get_monthly_sale_summary_of_an_agent?p_id=$agentId';
    }

    final response = await CrudPipeline().perform(endpoint, null, 'get');
    return SaleSummary(
      saleCount: response[0]['total_count'],
      saleTotalAmount: response[0]['total_price'],
    );
  }

  Future<List<Package>> fetchSoldPackages(
    String period,
    String agentId,
    int limit,
    int offset,
  ) async {
    String endpoint;
    if (period == 'Today') {
      endpoint =
          'get_today_sold_packages_of_agent?p_id=$agentId&p_limit=$limit&p_offset=$offset';
    } else if (period == 'This Week') {
      endpoint =
          'get_weekly_sold_packages_of_agent?p_id=$agentId&p_limit=$limit&p_offset=$offset';
    } else {
      endpoint =
          'get_monthly_sold_packages_of_agent?p_id=$agentId&p_limit=$limit&p_offset=$offset';
    }

    final response = await CrudPipeline().perform(endpoint, null, 'get');
    final List<Package> soldPackages = [];

    for (int i = 0; i < response.length; i++) {
      soldPackages.add(
        Package(
          id: response[i]['id']?.toString(),
          name: response[i]['name']?.toString() ?? '',
          code: response[i]['code']?.toString() ?? '',
          activeTime: (response[i]['active_time'] as num?)?.toInt() ?? 0,
          validity: (response[i]['validity'] as num?)?.toInt() ?? 0,
          loginLink: response[i]['login_link']?.toString() ?? '',
          price: (response[i]['price'] is String)
              ? double.tryParse(response[i]['price']) ?? 0.0
              : (response[i]['price'] as num?)?.toDouble() ?? 0.0,
          //soldBy: agentId,
          soldAt: response[i]['sold_at']?.toString(),
        ),
      );
    }

    return soldPackages;
  }

  Future<dynamic> addAgent(Agent agent) async {
    final agentJson = jsonEncode({
      'p_name': agent.name,
      'p_phone': agent.phone,
      'p_password': agent.password,
      'p_links': agent.links,
    });

    final response = await CrudPipeline().perform(
      'add_agent',
      agentJson,
      'post',
    );
    return response;
  }
}
