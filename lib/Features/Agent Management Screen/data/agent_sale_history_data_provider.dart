import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/sale_history_provider.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

class AgentSaleHistoryDataProvider implements SaleHistoryDataProvider {
  final AgentManagementState state;
  final BuildContext context;

  AgentSaleHistoryDataProvider({required this.state, required this.context});

  @override
  bool isLoadingSaleData() => state.isLoadingSaleData;

  @override
  bool isLoadingMore() => state.isLoadingMore;

  @override
  String getSelectedPeriod() => state.selectedSalesHistoryPeriod;

  @override
  int packageCount() => state.soldPackages.length;

  @override
  List<Package> getSoldPackages() => state.soldPackages;

  @override
  Future<void> onPeriodChanged(String period) async {
    context.read<AgentManagementBloc>().add(
      OnChangePeriodEvent(period: period),
    );
  }
}
