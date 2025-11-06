import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/data/agent_datasource.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/data/dashboard_datasource.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/data/package_management_datasource.dart';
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
        ),
      ) {
    on<LoadAgentsEvent>(_loadAgents);
    on<LoadAgentDetailsInitialEvent>(_loadAgentDetailsInitial);
    on<LoadSaleDataEvent>(_loadSaleData);
    on<LoadSaleHistoryEvent>(_loadSaleHistory);
    on<RestorePackageEvent>(_restorePackage);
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
}
