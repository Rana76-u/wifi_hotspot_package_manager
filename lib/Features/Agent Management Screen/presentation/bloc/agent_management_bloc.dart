import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/data/dashboard_datasource.dart';

class AgentManagementBloc
    extends Bloc<AgentManagementEvent, AgentManagementState> {
  AgentManagementBloc()
    : super(
        AgentManagementState(
          agents: [],
          agentCount: 0,
          isLoadingAgents: false,
          isErrorAgents: false,
        ),
      ) {
    on<LoadAgentsEvent>(_loadAgents);
  }

  void _loadAgents(LoadAgentsEvent event, emit) async {
    emit(
      state.copyWith(
        isLoadingAgents: true,
        agentCount: 0,
        isErrorAgents: false,
      ),
    );
    try {
      final agents = await DashboardDatasource().fetchAgentPerformance();
      emit(
        state.copyWith(
          agents: agents,
          agentCount: agents.length,
          isLoadingAgents: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoadingAgents: false, isErrorAgents: true));
    }
  }
}
