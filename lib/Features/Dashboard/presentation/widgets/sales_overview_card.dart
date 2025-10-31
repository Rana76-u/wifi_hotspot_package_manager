import 'package:flutter/material.dart';
import 'period_button.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_state.dart';

class SalesOverviewCard extends StatelessWidget {
  final DashboardState state;
  const SalesOverviewCard({super.key, required this.state});

  String getSoldPackageCountToShow() {
    if (state.selectedPeriod == 'Today') {
      return state.todaySaleCount.toString();
    } else if (state.selectedPeriod == 'This Week') {
      return state.thisWeekSaleCount.toString();
    } else {
      return state.thisMonthSaleCount.toString();
    }
  }

  String getRevenueToShow() {
    if (state.selectedPeriod == 'Today') {
      return state.todaySaleTotalAmount.toString();
    } else if (state.selectedPeriod == 'This Week') {
      return state.thisWeekSaleTotalAmount.toString();
    } else {
      return state.thisMonthSaleTotalAmount.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sales Overview',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),

          // Period Selector
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                PeriodButton(
                  period: 'Today',
                  isSelected: state.selectedPeriod == 'Today',
                ),
                PeriodButton(
                  period: 'This Week',
                  isSelected: state.selectedPeriod == 'This Week',
                ),
                PeriodButton(
                  period: 'This Month',
                  isSelected: state.selectedPeriod == 'This Month',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Packages Sold',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              Text(
                getSoldPackageCountToShow(),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Revenue',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              Text(
                getRevenueToShow(),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
