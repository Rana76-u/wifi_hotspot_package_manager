import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/widgets/add_edit_package_bottomsheet.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/widgets/available_package_card.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/widgets/sold_package_card.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/widgets/toggle_tabs.dart';
import 'package:wifi_hotspot_package_manager/Shared/Errors/custom_error_indicators.dart';
import 'package:wifi_hotspot_package_manager/Shared/Loading%20Indicators/custom_loading_indicators.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_appbar.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_snackbar.dart';
import 'package:wifi_hotspot_package_manager/Shared/widgets/total_card.dart';

class PackageManagementScreen extends StatefulWidget {
  const PackageManagementScreen({super.key});

  @override
  State<PackageManagementScreen> createState() =>
      _PackageManagementScreenState();
}

class _PackageManagementScreenState extends State<PackageManagementScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final currentTab = context
          .read<PackageManagementBloc>()
          .state
          .selectedTab;
      context.read<PackageManagementBloc>().add(
        LoadMorePackagesEvent(tab: currentTab),
      );
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9); // Trigger at 90% scroll
  }

  Future<void> _onRefresh() async {
    context.read<PackageManagementBloc>().add(
      LoadPackageManagementInitialData(),
    );
  }

  void _showAddPackageBottomSheet(
    BuildContext context,
    PackageManagementState state,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddPackageBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PackageManagementBloc, PackageManagementState>(
      listener: (context, state) {
        if (state.packageDeletingError.isNotEmpty) {
          CustomSnackBar.show(
            context: context,
            message: state.packageDeletingError,
            type: SnackBarType.failure,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: CustomAppBar(subtitle: 'Packages'),
          body: state.isRefreshing
              ? CustomLoadingIndicators().general()
              : state.isError
              ? CustomErrorIndicators().messageWithRetryButton(
                  message: 'Error Loading Packages',
                  buttonText: 'Retry',
                  onRetry: () {
                    _onRefresh();
                  },
                )
              : RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Available Packages Card
                        TotalCard(
                          title: 'Available Packages',
                          count: state.availablePackageCount.toString(),
                          icon: Icons.inventory_2_outlined,
                          backgroundColor: const Color(0xFFE3F2FD),
                        ),
                        const SizedBox(height: 16),

                        // Sold Packages Card
                        TotalCard(
                          title: 'Sold Packages',
                          count: state.soldPackageCount.toString(),
                          icon: Icons.shopping_cart_outlined,
                          backgroundColor: const Color(0xFFE8F5E9),
                        ),
                        const SizedBox(height: 20),
                        // Add Package Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _showAddPackageBottomSheet(context, state),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add Package'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Toggle Tabs
                        ToggleTabs(state: state),
                        const SizedBox(height: 20),
                        // Package Cards
                        if (state.selectedTab == 'Available') ...[
                          state.isLoadingAvailablePackages
                              ? CustomLoadingIndicators().general()
                              : Column(
                                  children: [
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: state.availablePackages.length,
                                      itemBuilder: (context, index) {
                                        return AvailablePackageCard(
                                          package:
                                              state.availablePackages[index],
                                        );
                                      },
                                    ),
                                    if (state.isLoadingMore)
                                      const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                  ],
                                ),
                        ] else ...[
                          state.isLoadingSoldPackages
                              ? CustomLoadingIndicators().general()
                              : Column(
                                  children: [
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: state.soldPackages.length,
                                      itemBuilder: (context, index) {
                                        return SoldPackageCard(
                                          package: state.soldPackages[index],
                                          onRestore: () {
                                            context
                                                .read<PackageManagementBloc>()
                                                .add(
                                                  RestorePackageEvent(
                                                    context: context,
                                                    id: state
                                                        .soldPackages[index]
                                                        .id!,
                                                  ),
                                                );
                                          },
                                        );
                                      },
                                    ),
                                    if (state.isLoadingMore)
                                      const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                  ],
                                ),
                        ],
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
