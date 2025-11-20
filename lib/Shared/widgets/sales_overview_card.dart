import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/sales_data_provider.dart';
import 'package:wifi_hotspot_package_manager/Shared/Loading%20Indicators/custom_loading_indicators.dart';
import 'period_button.dart';

class SalesOverviewCard extends StatelessWidget {
  final SalesDataProvider dataProvider;

  const SalesOverviewCard({super.key, required this.dataProvider});

  final String title = 'Sales Overview';
  final List<String> periods = const ['Today', 'This Week', 'This Month'];

  String _getSoldPackageCountToShow() {
    final period = dataProvider.getSelectedPeriod();
    if (period == 'Today') {
      return dataProvider.getTodaySaleCount().toString();
    } else if (period == 'This Week') {
      return dataProvider.getThisWeekSaleCount().toString();
    } else {
      return dataProvider.getThisMonthSaleCount().toString();
    }
  }

  String _getRevenueToShow() {
    final period = dataProvider.getSelectedPeriod();
    if (period == 'Today') {
      return dataProvider.getTodaySaleTotalAmount().toString();
    } else if (period == 'This Week') {
      return dataProvider.getThisWeekSaleTotalAmount().toString();
    } else {
      return dataProvider.getThisMonthSaleTotalAmount().toString();
    }
  }

  Future<void> _onPeriodSelected(String period) async {
    await dataProvider.onPeriodChanged(period);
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
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
              children: periods.map((period) {
                return PeriodButton(
                  period: period,
                  isSelected: dataProvider.getSelectedPeriod() == period,
                  onTap: () => _onPeriodSelected(period),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // Stats
          dataProvider.isLoadingSaleData()
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: CustomLoadingIndicators().general(),
                )
              : Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Packages Sold',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          _getSoldPackageCountToShow(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Revenue',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          _getRevenueToShow(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}
