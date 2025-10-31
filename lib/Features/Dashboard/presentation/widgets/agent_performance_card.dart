import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_state.dart';
import 'agent_card.dart';

class AgentPerformanceCard extends StatelessWidget {
  final DashboardState state;
  const AgentPerformanceCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Agent Performance',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),

          ListView.builder(
            shrinkWrap: true,
            itemCount: state.agentPerformance.length,
            itemBuilder: (context, index) {
              final agent = state.agentPerformance[index];
              return AgentCard(
                rank: '#${agent.rank.toString()}',
                name: agent.name,
                packages: '${agent.packageCount.toString()} Packages',
                sales: '${agent.salesAmount.toString()} SAR',
              );
            },
          ),
        ],
      ),
    );
  }
}
