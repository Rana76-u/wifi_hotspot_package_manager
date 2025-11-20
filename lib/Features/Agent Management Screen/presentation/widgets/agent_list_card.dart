import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/widgets/agent_list_item.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/widgets/agent_loading_shimmer.dart';
import 'package:wifi_hotspot_package_manager/Shared/Errors/custom_error_indicators.dart';

class AgentListCard extends StatelessWidget {
  final AgentManagementState state;
  const AgentListCard({super.key, required this.state});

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
          state.isLoadingAgents || state.isDeletingAgent
              ? AgentCardShimmer()
              : state.isErrorAgents
              ? CustomErrorIndicators().messageWithRetryButton(
                  message: 'Failed to load agents. Try again',
                  buttonText: 'Retry',
                  onRetry: () async {
                    context.read<AgentManagementBloc>().add(LoadAgentsEvent());
                  },
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: state.agents.length,
                  itemBuilder: (context, index) {
                    final agent = state.agents[index];
                    return AgentListItem(agent: agent);
                  },
                ),
        ],
      ),
    );
  }
}
