import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/data/dashboard_datasource.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc()
    : super(
        DashboardState(
          todaySaleCount: 0,
          todaySaleTotalAmount: 0,
          thisWeekSaleCount: 0,
          thisWeekSaleTotalAmount: 0,
          thisMonthSaleCount: 0,
          thisMonthSaleTotalAmount: 0,
          selectedPeriod: 'Today',
          agentPerformance: [],
          isLoading: false,
          isError: false,
          isLoadingSaleData: false,
        ),
      ) {
    on<LoadDashboardInitialData>(_loadDashboardInitialData);
    on<LoadSaleSummary>(_loadSaleSummary);
    on<UpdateSelectedPeriod>(_updateSelectedPeriod);
  }

  Future<void> _loadDashboardInitialData(
    LoadDashboardInitialData event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, isError: false));
    try {
      await _loadSaleSummary(LoadSaleSummary(period: 'Today'), emit);
      await _loadAgentPerformance(emit);
    } catch (e) {
      emit(state.copyWith(isLoading: false, isError: true));
    }
  }

  Future<void> _loadSaleSummary(
    LoadSaleSummary event,
    Emitter<DashboardState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoadingSaleData: true,
        isError: false,
        selectedPeriod: event.period,
      ),
    );
    try {
      final saleSummary = await DashboardDatasource().fetchSaleSummary(
        event.period,
      );

      if (event.period == 'Today') {
        emit(
          state.copyWith(
            isLoadingSaleData: false,
            todaySaleCount: saleSummary.saleCount,
            todaySaleTotalAmount: saleSummary.saleTotalAmount,
          ),
        );
      } else if (event.period == 'This Week') {
        emit(
          state.copyWith(
            isLoadingSaleData: false,
            thisWeekSaleCount: saleSummary.saleCount,
            thisWeekSaleTotalAmount: saleSummary.saleTotalAmount,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoadingSaleData: false,
            thisMonthSaleCount: saleSummary.saleCount,
            thisMonthSaleTotalAmount: saleSummary.saleTotalAmount,
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(isLoadingSaleData: false, isError: true));
    }
  }

  Future<void> _updateSelectedPeriod(
    UpdateSelectedPeriod event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(selectedPeriod: event.period));
  }

  Future<void> _loadAgentPerformance(Emitter<DashboardState> emit) async {
    emit(state.copyWith(isLoading: true, isError: false));
    try {
      final agentPerformance = await DashboardDatasource()
          .fetchAgentPerformance();

      emit(
        state.copyWith(isLoading: false, agentPerformance: agentPerformance),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, isError: true));
    }
  }
}
