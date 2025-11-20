import 'package:wifi_hotspot_package_manager/Shared/Entities/agent_performance.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

class AgentManagementState {
  final int agentCount;
  final List<AgentPerformance> agents;
  final bool isLoadingAgents;
  final bool isErrorAgents;

  final String selectedAgentId;

  final String selectedSalesOverviewPeriod;
  final num saleCount;
  final num saleTotalAmount;
  final bool isLoadingSaleData;
  final bool isErrorSaleData;

  final String selectedSalesHistoryPeriod;
  final List<Package> soldPackages;
  final bool isLoadingSaleHistory;
  final bool isErrorSaleHistory;

  final bool isAddingOrUpdatingAgent;
  final String agentAddingOrUpdatingError;
  final bool isDeletingAgent;
  final String agentDeletingError;

  final int limit;
  final int offset;
  final bool isLoadingMore;
  final bool hasReachedMax;

  AgentManagementState({
    required this.agents,
    required this.agentCount,
    required this.isLoadingAgents,
    required this.isErrorAgents,
    required this.selectedAgentId,
    required this.selectedSalesOverviewPeriod,
    required this.saleCount,
    required this.saleTotalAmount,
    required this.isLoadingSaleData,
    required this.isErrorSaleData,
    required this.selectedSalesHistoryPeriod,
    required this.soldPackages,
    required this.isLoadingSaleHistory,
    required this.isErrorSaleHistory,
    required this.isAddingOrUpdatingAgent,
    required this.agentAddingOrUpdatingError,
    required this.isDeletingAgent,
    required this.agentDeletingError,
    required this.limit,
    required this.offset,
    required this.isLoadingMore,
    required this.hasReachedMax,
  });

  AgentManagementState copyWith({
    List<AgentPerformance>? agents,
    int? agentCount,
    bool? isLoadingAgents,
    bool? isErrorAgents,
    String? selectedAgentId,
    String? selectedSalesOverviewPeriod,
    num? saleCount,
    num? saleTotalAmount,
    bool? isLoadingSaleData,
    bool? isErrorSaleData,
    String? selectedSalesHistoryPeriod,
    List<Package>? soldPackages,
    bool? isLoadingSaleHistory,
    bool? isErrorSaleHistory,
    bool? isAddingOrUpdatingAgent,
    String? agentAddingOrUpdatingError,
    bool? isDeletingAgent,
    String? agentDeletingError,
    int? limit,
    int? offset,
    bool? isLoadingMore,
    bool? hasReachedMax,
  }) {
    return AgentManagementState(
      agents: agents ?? this.agents,
      agentCount: agentCount ?? this.agentCount,
      isLoadingAgents: isLoadingAgents ?? this.isLoadingAgents,
      isErrorAgents: isErrorAgents ?? this.isErrorAgents,
      selectedAgentId: selectedAgentId ?? this.selectedAgentId,
      selectedSalesOverviewPeriod:
          selectedSalesOverviewPeriod ?? this.selectedSalesOverviewPeriod,
      saleCount: saleCount ?? this.saleCount,
      saleTotalAmount: saleTotalAmount ?? this.saleTotalAmount,
      isLoadingSaleData: isLoadingSaleData ?? this.isLoadingSaleData,
      isErrorSaleData: isErrorSaleData ?? this.isErrorSaleData,
      selectedSalesHistoryPeriod:
          selectedSalesHistoryPeriod ?? this.selectedSalesHistoryPeriod,
      soldPackages: soldPackages ?? this.soldPackages,
      isLoadingSaleHistory: isLoadingSaleHistory ?? this.isLoadingSaleHistory,
      isErrorSaleHistory: isErrorSaleHistory ?? this.isErrorSaleHistory,
      isAddingOrUpdatingAgent:
          isAddingOrUpdatingAgent ?? this.isAddingOrUpdatingAgent,
      agentAddingOrUpdatingError:
          agentAddingOrUpdatingError ?? this.agentAddingOrUpdatingError,
      isDeletingAgent: isDeletingAgent ?? this.isDeletingAgent,
      agentDeletingError: agentDeletingError ?? this.agentDeletingError,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}
