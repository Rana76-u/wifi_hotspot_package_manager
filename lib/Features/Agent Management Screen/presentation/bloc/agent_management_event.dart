import 'package:flutter/widgets.dart';

abstract class AgentManagementEvent {}

class LoadAgentsEvent extends AgentManagementEvent {}

class AddAgentEvent extends AgentManagementEvent {}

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
  LoadSaleHistoryEvent({required this.period});
}

class RestorePackageEvent extends AgentManagementEvent {
  final String id;
  final BuildContext context;
  RestorePackageEvent({required this.id, required this.context});
}
