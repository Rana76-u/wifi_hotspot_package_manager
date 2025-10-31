import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/widgets/header_card.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/widgets/package_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/Errors/custom_error_indicators.dart';
import 'package:wifi_hotspot_package_manager/Shared/Loading%20Indicators/custom_loading_indicators.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_appbar.dart';

class PackageStatsScreen extends StatelessWidget {
  const PackageStatsScreen({super.key});

  Future<void> _onRefresh(BuildContext context) async {
    context.read<PackageGeneratorBloc>().add(LoadPackageStatsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PackageGeneratorBloc, PackageGeneratorState>(
      listener: (context, state) {
        if (state.isErrorStats) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Failed to load stats')));
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: false,
          child: Scaffold(
            appBar: CustomAppBar(
              subtitle: 'Generate Package',
              enableBackButton: false,
            ),
            backgroundColor: Colors.grey[50],
            body: RefreshIndicator(
              onRefresh: () => _onRefresh(context),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Card
                        HeaderCard(),
                        const SizedBox(height: 24),
                        // Package Selection Title
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 17,
                            vertical: 20,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(width: 0.5, color: Colors.grey),
                          ),
                          child: state.isLoadingStats
                              ? CustomLoadingIndicators().general()
                              : state.isErrorStats
                              ? CustomErrorIndicators().messageWithRetryButton(
                                  message: 'Failed to load stats',
                                  buttonText: 'Retry',
                                  onRetry: () => _onRefresh(context),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Select Package Type',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    state.stats.isEmpty
                                        ? const Center(
                                            child: Text(
                                              'No packages available',
                                            ),
                                          )
                                        : ListView.builder(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: state.stats.length,
                                            itemBuilder: (context, index) {
                                              return Padding(
                                                padding: EdgeInsets.only(
                                                  bottom:
                                                      index <
                                                          state.stats.length - 1
                                                      ? 12
                                                      : 0,
                                                ),
                                                child: PackageCard(
                                                  title:
                                                      '${state.stats[index].packageType} Days Package',
                                                  price:
                                                      '${state.stats[index].price} SAR',
                                                  available:
                                                      '${state.stats[index].count} available',
                                                  packageType: state
                                                      .stats[index]
                                                      .packageType
                                                      .toString(),
                                                ),
                                              );
                                            },
                                          ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
