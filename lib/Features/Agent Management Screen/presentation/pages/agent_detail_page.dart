import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/data/agent_sale_data_provider.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/data/agent_sale_history_data_provider.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/widgets/agent_header.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/agent_performance.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_appbar.dart';
import 'package:wifi_hotspot_package_manager/Shared/widgets/sales_overview_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/widgets/sold_packages_history_card.dart';

class AgentDetailPage extends StatelessWidget {
  final AgentPerformance agent;
  const AgentDetailPage({super.key, required this.agent});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(subtitle: agent.name),
      body: BlocConsumer<AgentManagementBloc, AgentManagementState>(
        listener: (context, state) {},
        builder: (context, state) {
          final agentSaleDataProvider = AgentSaleDataProvider(
            state: state,
            context: context,
          );

          final agentSaleHistoryDataProvider = AgentSaleHistoryDataProvider(
            state: state,
            context: context,
          );

          return RefreshIndicator(
            onRefresh: () async {
              context.read<AgentManagementBloc>().add(
                LoadAgentDetailsInitialEvent(agentId: agent.id),
              );
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Header Card
                    AgentHeader(agent: agent),

                    const SizedBox(height: 20),

                    /* // Total Packages Sold Card
                    TotalCard(
                      title: 'Total Packages Sold',
                      count: '10',
                      icon: Icons.inventory_2_outlined,
                      backgroundColor: const Color(0xFFE8F0FE),
                    ),

                    const SizedBox(height: 8),

                    // Total Sales Card
                    TotalCard(
                      title: 'Total Sales',
                      count: '204 SAR',
                      icon: Icons.attach_money,
                      backgroundColor: const Color(0xFFE8F5E9),
                    ), */
                    const SizedBox(height: 20),

                    // Sales Overview Card
                    SalesOverviewCard(dataProvider: agentSaleDataProvider),

                    const SizedBox(height: 20),

                    // Sales History Card
                    SoldPackagesHistoryCard(
                      dataProvider: agentSaleHistoryDataProvider,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
