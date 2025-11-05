import 'package:wifi_hotspot_package_manager/Shared/Entities/agent_performance.dart';

class AgentManagementState {
  final int agentCount;
  final List<AgentPerformance> agents;
  final bool isLoadingAgents;
  final bool isErrorAgents;

  AgentManagementState({
    required this.agents,
    required this.agentCount,
    required this.isLoadingAgents,
    required this.isErrorAgents,
  });

  AgentManagementState copyWith({
    List<AgentPerformance>? agents,
    int? agentCount,
    bool? isLoadingAgents,
    bool? isErrorAgents,
  }) {
    return AgentManagementState(
      agents: agents ?? this.agents,
      agentCount: agentCount ?? this.agentCount,
      isLoadingAgents: isLoadingAgents ?? this.isLoadingAgents,
      isErrorAgents: isErrorAgents ?? this.isErrorAgents,
    );
  }
}
