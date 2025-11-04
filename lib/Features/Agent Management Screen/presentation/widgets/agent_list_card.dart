import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/widgets/agent_list_item.dart';

class AgentListCard extends StatelessWidget {
  const AgentListCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Agent List',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 20),
          AgentListItem(
            name: 'Sarah Agent',
            initials: 'SA',
            color: const Color(0xFF4169FF),
            todaySales: 0,
            monthSales: 0,
            totalSales: 12,
            totalAmount: '415.00 SAR',
            isTop: true,
          ),
          const SizedBox(height: 12),
          AgentListItem(
            name: 'Mike Agent',
            initials: 'MA',
            color: const Color(0xFF4169FF),
            todaySales: 0,
            monthSales: 2,
            totalSales: 9,
            totalAmount: '285.00 SAR',
          ),
          const SizedBox(height: 12),
          AgentListItem(
            name: 'John Agent',
            initials: 'JA',
            color: const Color(0xFF4169FF),
            todaySales: 0,
            monthSales: 1,
            totalSales: 9,
            totalAmount: '250.00 SAR',
          ),
        ],
      ),
    );
  }
}
