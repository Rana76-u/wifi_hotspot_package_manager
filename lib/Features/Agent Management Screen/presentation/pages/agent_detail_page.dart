import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/widgets/agent_header.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/agent_performance.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_appbar.dart';
import 'package:wifi_hotspot_package_manager/Shared/widgets/total_card.dart';

class AgentDetailPage extends StatelessWidget {
  final AgentPerformance agent;
  const AgentDetailPage({super.key, required this.agent});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(subtitle: agent.name),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Header Card
                AgentHeader(agent: agent),

                const SizedBox(height: 20),

                // Total Packages Sold Card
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
                ),

                // Sales Breakdown Card
                const SizedBox(height: 20),

                // Sales History Card
              ],
            ),
          ),
        ),
      ),
    );
  }
}
