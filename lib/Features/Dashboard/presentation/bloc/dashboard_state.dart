import 'package:wifi_hotspot_package_manager/Shared/Entities/agent_performance.dart';

class DashboardState {
  final num todaySaleCount;
  final num todaySaleTotalAmount;
  final num thisWeekSaleCount;
  final num thisWeekSaleTotalAmount;
  final num thisMonthSaleCount;
  final num thisMonthSaleTotalAmount;
  final String selectedPeriod;
  final List<AgentPerformance> agentPerformance;
  final bool isLoading;
  final bool isError;
  final bool isLoadingSaleData;

  DashboardState({
    required this.todaySaleCount,
    required this.todaySaleTotalAmount,
    required this.thisWeekSaleCount,
    required this.thisWeekSaleTotalAmount,
    required this.thisMonthSaleCount,
    required this.thisMonthSaleTotalAmount,
    required this.selectedPeriod,
    required this.agentPerformance,
    required this.isLoading,
    required this.isError,
    required this.isLoadingSaleData,
  });

  DashboardState copyWith({
    num? todaySaleCount,
    num? todaySaleTotalAmount,
    num? thisWeekSaleCount,
    num? thisWeekSaleTotalAmount,
    num? thisMonthSaleCount,
    num? thisMonthSaleTotalAmount,
    String? selectedPeriod,
    List<AgentPerformance>? agentPerformance,
    bool? isLoading,
    bool? isError,
    bool? isLoadingSaleData,
  }) {
    return DashboardState(
      todaySaleCount: todaySaleCount ?? this.todaySaleCount,
      todaySaleTotalAmount: todaySaleTotalAmount ?? this.todaySaleTotalAmount,
      thisWeekSaleCount: thisWeekSaleCount ?? this.thisWeekSaleCount,
      thisWeekSaleTotalAmount:
          thisWeekSaleTotalAmount ?? this.thisWeekSaleTotalAmount,
      thisMonthSaleCount: thisMonthSaleCount ?? this.thisMonthSaleCount,
      thisMonthSaleTotalAmount:
          thisMonthSaleTotalAmount ?? this.thisMonthSaleTotalAmount,
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      agentPerformance: agentPerformance ?? this.agentPerformance,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      isLoadingSaleData: isLoadingSaleData ?? this.isLoadingSaleData,
    );
  }
}
