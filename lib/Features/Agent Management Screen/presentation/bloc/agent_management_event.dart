import 'package:flutter/widgets.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/agent.dart';

abstract class AgentManagementEvent {}

class LoadAgentsEvent extends AgentManagementEvent {}

class AddAgentEvent extends AgentManagementEvent {
  final Agent agent;
  AddAgentEvent({required this.agent});
}

class UpdateAgentEvent extends AgentManagementEvent {
  final Agent agent;
  UpdateAgentEvent({required this.agent});
}

class DeleteAgentEvent extends AgentManagementEvent {
  final String agentId;
  final BuildContext context;
  DeleteAgentEvent({required this.agentId, required this.context});
}

class LoadAgentDetailsInitialEvent extends AgentManagementEvent {
  final String agentId;
  LoadAgentDetailsInitialEvent({required this.agentId});
}

class LoadSaleDataEvent extends AgentManagementEvent {
  final String period;
  LoadSaleDataEvent({required this.period});
}

class LoadSaleHistoryEvent extends AgentManagementEvent {
  final String period;
  final int limit;
  final int offset;
  LoadSaleHistoryEvent({
    required this.period,
    required this.limit,
    required this.offset,
  });
}

class RestorePackageEvent extends AgentManagementEvent {
  final String id;
  final BuildContext context;
  RestorePackageEvent({required this.id, required this.context});
}

class OnChangePeriodEvent extends AgentManagementEvent {
  final String period;
  OnChangePeriodEvent({required this.period});
}
