import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/sales_data_provider.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_state.dart';

// Concrete implementation for Dashboard
class DashboardSalesDataProvider implements SalesDataProvider {
  final DashboardState state;
  final BuildContext context;

  DashboardSalesDataProvider({required this.state, required this.context});

  @override
  bool isLoadingSaleData() => state.isLoadingSaleData;

  @override
  num getTodaySaleCount() => state.todaySaleCount;

  @override
  num getThisWeekSaleCount() => state.thisWeekSaleCount;

  @override
  num getThisMonthSaleCount() => state.thisMonthSaleCount;

  @override
  num getTodaySaleTotalAmount() => state.todaySaleTotalAmount;

  @override
  num getThisWeekSaleTotalAmount() => state.thisWeekSaleTotalAmount;

  @override
  num getThisMonthSaleTotalAmount() => state.thisMonthSaleTotalAmount;

  @override
  String getSelectedPeriod() => state.selectedPeriod;

  @override
  Future<void> onPeriodChanged(String period) async {
    context.read<DashboardBloc>().add(LoadSaleSummary(period: period));
  }
}
