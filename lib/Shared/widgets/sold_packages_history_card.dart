import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/sale_history_provider.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/widgets/sold_package_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/Loading%20Indicators/custom_loading_indicators.dart';
import 'period_button.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SoldPackagesHistoryCard extends StatelessWidget {
  final SaleHistoryDataProvider dataProvider;

  const SoldPackagesHistoryCard({super.key, required this.dataProvider});

  final String title = 'Sales History';
  final List<String> periods = const ['Today', 'This Week', 'This Month'];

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

          // Packages
          (dataProvider.packageCount() == 0 && !dataProvider.isLoadingMore())
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'No sales found for the selected period.',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                )
              : Column(
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: dataProvider.packageCount(),
                      itemBuilder: (context, index) {
                        return SoldPackageCard(
                          package: dataProvider.getSoldPackages()[index],
                          onRestore: () {
                            context.read<PackageManagementBloc>().add(
                              RestorePackageEvent(
                                context: context,
                                id: dataProvider.getSoldPackages()[index].id!,
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    dataProvider.isLoadingMore()
                        ? Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: CustomLoadingIndicators().general(),
                          )
                        : const SizedBox.shrink(),
                  ],
                ),
        ],
      ),
    );
  }
}
