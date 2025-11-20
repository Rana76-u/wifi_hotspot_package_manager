import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/sales_data_provider.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';

class AgentSaleDataProvider implements SalesDataProvider {
  final AgentManagementState state;
  final BuildContext context;

  AgentSaleDataProvider({required this.state, required this.context});

  @override
  bool isLoadingSaleData() => state.isLoadingSaleData;

  @override
  String getSelectedPeriod() => state.selectedSalesOverviewPeriod;

  @override
  num getThisMonthSaleCount() => state.saleCount;

  @override
  num getThisMonthSaleTotalAmount() => state.saleTotalAmount;

  @override
  num getThisWeekSaleCount() => state.saleCount;

  @override
  num getThisWeekSaleTotalAmount() => state.saleTotalAmount;

  @override
  num getTodaySaleCount() => state.saleCount;

  @override
  num getTodaySaleTotalAmount() => state.saleTotalAmount;

  @override
  Future<void> onPeriodChanged(String period) async {
    context.read<AgentManagementBloc>().add(LoadSaleDataEvent(period: period));
  }
}
