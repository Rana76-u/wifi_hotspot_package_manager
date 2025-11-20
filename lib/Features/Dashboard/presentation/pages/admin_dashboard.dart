import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/data/dashboard_sales_data_provider.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/widgets/agent_performance_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/widgets/sales_overview_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/widgets/total_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_appbar.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_event.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_snackbar.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String selectedPeriod = 'Today';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DashboardBloc, DashboardState>(
      listener: (context, state) {
        if (state.isError) {
          CustomSnackBar.show(
            context: context,
            message: 'Error loading data',
            type: SnackBarType.failure,
          );
        }
      },
      builder: (context, state) {
        // Data Provider Dependency Injection
        final salesDataProvider = DashboardSalesDataProvider(
          state: state,
          context: context,
        );

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: CustomAppBar(subtitle: 'Admin Dashboard'),
          body: RefreshIndicator(
            onRefresh: () async {
              context.read<DashboardBloc>().add(LoadDashboardInitialData());
            },
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.isError
                ? const Center(child: Text('Error loading data'))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Total Packages Sold Card - Today
                        TotalCard(
                          title: 'Today\'s Total Packages Sold',
                          count: state.todaySaleCount.toString(),
                          icon: Icons.inventory_2_outlined,
                          backgroundColor: const Color(0xFFE8F0FE),
                        ),

                        const SizedBox(height: 16),

                        // Total Sales Card
                        TotalCard(
                          title: 'Today\'s Total Sales Amount',
                          count: '${state.todaySaleTotalAmount} SAR',
                          icon: Icons.attach_money,
                          backgroundColor: const Color(0xFFE8F5E9),
                        ),
                        const SizedBox(height: 24),

                        // Sales Overview Card
                        SalesOverviewCard(dataProvider: salesDataProvider),
                        const SizedBox(height: 24),

                        // Agent Performance Card
                        AgentPerformanceCard(state: state),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
