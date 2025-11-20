import 'package:flutter/material.dart';

import 'package:wifi_hotspot_package_manager/Core/helper%20functions/get_initials.dart';
import 'package:wifi_hotspot_package_manager/Core/router/custom_router.dart';

class AgentHeader extends StatelessWidget {
  final String agentName;
  const AgentHeader({super.key, required this.agentName});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        //Back Icon
        IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () {
            CustomRouter().pop(context);
          },
        ),
        const SizedBox(width: 20),
        // Avatar
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Center(
            child: Text(
              GetInitials().getUsernameInitials(agentName),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Name and phone
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // name
            Text(agentName, style: const TextStyle(fontSize: 15)),
          ],
        ),
        const Spacer(),
        // role
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              "Agent",
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }
}
