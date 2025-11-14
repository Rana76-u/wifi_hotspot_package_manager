import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:wifi_hotspot_package_manager/Core/network/apiclient.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/data/agent_datasource.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/data/dashboard_datasource.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/data/package_management_datasource.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/agent_performance.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_snackbar.dart';

class AgentManagementBloc
    extends Bloc<AgentManagementEvent, AgentManagementState> {
  AgentManagementBloc()
    : super(
        AgentManagementState(
          agents: [],
          agentCount: 0,
          isLoadingAgents: false,
          isErrorAgents: false,
          selectedAgentId: '',
          selectedSalesOverviewPeriod: 'Today',
          saleCount: 0,
          saleTotalAmount: 0,
          isLoadingSaleData: false,
          isErrorSaleData: false,
          selectedSalesHistoryPeriod: 'Today',
          soldPackages: [],
          isLoadingSaleHistory: false,
          isErrorSaleHistory: false,
          isAddingOrUpdatingAgent: false,
          agentAddingOrUpdatingError: '',
          isDeletingAgent: false,
          agentDeletingError: '',
        ),
      ) {
    on<LoadAgentsEvent>(_loadAgents);
    on<LoadAgentDetailsInitialEvent>(_loadAgentDetailsInitial);
    on<LoadSaleDataEvent>(_loadSaleData);
    on<LoadSaleHistoryEvent>(_loadSaleHistory);
    on<RestorePackageEvent>(_restorePackage);
    on<AddAgentEvent>(_addAgent);
    on<UpdateAgentEvent>(_updateAgent);
    on<DeleteAgentEvent>(_deleteAgent);
  }

  Future<void> _loadAgents(LoadAgentsEvent event, emit) async {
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

  Future<void> _loadAgentDetailsInitial(
    LoadAgentDetailsInitialEvent event,
    emit,
  ) async {
    emit(state.copyWith(selectedAgentId: event.agentId));
    await _loadSaleData(LoadSaleDataEvent(period: 'Today'), emit);
    await _loadSaleHistory(LoadSaleHistoryEvent(period: 'Today'), emit);
  }

  Future<void> _loadSaleData(LoadSaleDataEvent event, emit) async {
    emit(
      state.copyWith(
        isLoadingSaleData: true,
        isErrorSaleData: false,
        selectedSalesOverviewPeriod: event.period,
        saleCount: 0,
        saleTotalAmount: 0,
      ),
    );
    try {
      final saleData = await AgentDatasource().fetchSaleSummary(
        event.period,
        state.selectedAgentId,
      );
      emit(
        state.copyWith(
          saleCount: saleData.saleCount,
          saleTotalAmount: saleData.saleTotalAmount,
          isLoadingSaleData: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoadingSaleData: false, isErrorSaleData: true));
    }
  }

  Future<void> _loadSaleHistory(LoadSaleHistoryEvent event, emit) async {
    emit(
      state.copyWith(
        isLoadingSaleHistory: true,
        isErrorSaleHistory: false,
        selectedSalesHistoryPeriod: event.period,
        saleCount: 0,
        saleTotalAmount: 0,
      ),
    );
    try {
      final soldPackages = await AgentDatasource().fetchSoldPackages(
        event.period,
        state.selectedAgentId,
        20,
        0,
      );
      emit(
        state.copyWith(soldPackages: soldPackages, isLoadingSaleHistory: false),
      );
    } catch (e) {
      emit(
        state.copyWith(isLoadingSaleHistory: false, isErrorSaleHistory: true),
      );
    }
  }

  Future<void> _restorePackage(
    RestorePackageEvent event,
    Emitter<AgentManagementState> emit,
  ) async {
    try {
      emit(state.copyWith(isLoadingSaleHistory: true));
      final response = await PackageManagementDataSource().restorePackage(
        event.id,
      );
      if (response[0]['success'] == true) {
        emit(
          state.copyWith(
            isLoadingSaleHistory: false,
            soldPackages: state.soldPackages
                .where((package) => package.id != event.id)
                .toList(),
          ),
        );

        if (event.context.mounted) {
          CustomSnackBar.show(
            context: event.context,
            message: 'Package restored successfully',
            type: SnackBarType.success,
          );
        }
      } else {
        emit(state.copyWith(isLoadingSaleHistory: false));

        if (event.context.mounted) {
          CustomSnackBar.show(
            context: event.context,
            message: response[0]['message'],
            type: SnackBarType.failure,
          );
        }
      }
    } catch (e) {
      emit(state.copyWith(isLoadingSaleHistory: false));

      if (event.context.mounted) {
        CustomSnackBar.show(
          context: event.context,
          message: 'Failed to restore package. Please try again.',
          type: SnackBarType.failure,
        );
      }
    }
  }

  Future<void> _addAgent(
    AddAgentEvent event,
    Emitter<AgentManagementState> emit,
  ) async {
    emit(
      state.copyWith(
        isAddingOrUpdatingAgent: true,
        agentAddingOrUpdatingError: '',
      ),
    );
    try {
      final response = await AgentDatasource().addAgent(event.agent);
      if (response != null && response[0]['id'] != null) {
        final newAgent = AgentPerformance(
          rank: 0,
          id: response[0]['id'],
          name: response[0]['name'],
          packageCount: 0,
          salesAmount: 0,
        );
        emit(
          state.copyWith(
            isAddingOrUpdatingAgent: false,
            agents: [...state.agents, newAgent],
            agentCount: state.agentCount + 1,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isAddingOrUpdatingAgent: false,
            agentAddingOrUpdatingError: response[0]['message'],
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isAddingOrUpdatingAgent: false,
          agentAddingOrUpdatingError: e.toString(),
        ),
      );
    }
  }

  Future<void> _updateAgent(
    UpdateAgentEvent event,
    Emitter<AgentManagementState> emit,
  ) async {
    emit(
      state.copyWith(
        isAddingOrUpdatingAgent: true,
        agentAddingOrUpdatingError: '',
      ),
    );
    try {
      final result = await ApiClient(client: http.Client()).request<dynamic>(
        endpoint: 'update_agent_details',
        method: HttpMethod.post,
        body: event.agent.toJson(),
      );
      if (result.isSuccess && result.data != null) {
        // update the agent details in the state
        final agentIndex = state.agents.indexWhere(
          (agent) => agent.id == event.agent.id,
        );
        if (agentIndex != -1) {
          state.agents[agentIndex] = AgentPerformance(
            rank: state.agents[agentIndex].rank,
            id: state.agents[agentIndex].id,
            name: event.agent.name,
            packageCount: state.agents[agentIndex].packageCount,
            salesAmount: state.agents[agentIndex].salesAmount,
          );
        }
        emit(state.copyWith(isAddingOrUpdatingAgent: false));
      } else {
        emit(
          state.copyWith(
            isAddingOrUpdatingAgent: false,
            agentAddingOrUpdatingError: result.error,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isAddingOrUpdatingAgent: false,
          agentAddingOrUpdatingError: e.toString(),
        ),
      );
    }
  }

  Future<void> _deleteAgent(
    DeleteAgentEvent event,
    Emitter<AgentManagementState> emit,
  ) async {
    emit(state.copyWith(isDeletingAgent: true, agentDeletingError: ''));
    try {
      final result = await ApiClient(client: http.Client()).request<dynamic>(
        endpoint: 'delete_agent',
        method: HttpMethod.post,
        body: {'p_id': event.agentId},
      );
      if (result.isSuccess && result.data != null) {
        emit(
          state.copyWith(
            isDeletingAgent: false,
            agents: state.agents
                .where((agent) => agent.id != event.agentId)
                .toList(),
            agentCount: state.agentCount - 1,
          ),
        );
        if (event.context.mounted) {
          CustomSnackBar.show(
            context: event.context,
            message: 'Agent Deleted Successfully',
            type: SnackBarType.success,
          );
        }
      } else {
        emit(
          state.copyWith(
            isDeletingAgent: false,
            agentDeletingError: result.error,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isDeletingAgent: false,
          agentDeletingError: e.toString(),
        ),
      );
    }
  }
}
