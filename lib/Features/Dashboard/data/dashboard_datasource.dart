import 'package:wifi_hotspot_package_manager/Core/network/crud_pipeline.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/domain/entities/agent_performance.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/domain/entities/sale_summary.dart';

class DashboardDatasource {
  Future<SaleSummary> fetchSaleSummary(String period) async {
    String endpoint;
    if (period == 'Today') {
      endpoint = 'get_today_sale_summary';
    } else if (period == 'This Week') {
      endpoint = 'get_week_sale_summary';
    } else {
      endpoint = 'get_month_sale_summary';
    }

    final response = await CrudPipeline().perform(endpoint, null, 'get');
    return SaleSummary(
      saleCount: response[0]['total_count'],
      saleTotalAmount: response[0]['total_price'],
    );
  }

  Future<List<AgentPerformance>> fetchAgentPerformance() async {
    final response = await CrudPipeline().perform(
      'get_today_sale_summary_of_agents',
      null,
      'get',
    );

    final List<AgentPerformance> agentPerformance = [];
    for (int i = 0; i < response.length; i++) {
      print(response[i]['rank']);
      print(response[i]['name']);
      print(response[i]['total_count']);
      print(response[i]['total_price']);
      agentPerformance.add(
        AgentPerformance(
          rank: response[i]['rank'],
          name: response[i]['name'],
          packageCount: response[i]['total_count'],
          salesAmount: response[i]['total_price'],
        ),
      );
    }

    return agentPerformance;
  }
}
