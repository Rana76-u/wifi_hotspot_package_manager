import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Core/offline_storage.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/data/agent_sale_data_provider.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/data/agent_sale_history_data_provider.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/widgets/agent_header.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_appbar.dart';
import 'package:wifi_hotspot_package_manager/Shared/widgets/sales_overview_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/widgets/sold_packages_history_card.dart';

class AgentDetailPage extends StatefulWidget {
  final String agentId;
  final String agentName;
  // if it's the agent himself or not
  final bool isCurrentUser;
  const AgentDetailPage({
    super.key,
    required this.agentId,
    required this.agentName,
    required this.isCurrentUser,
  });

  @override
  State<AgentDetailPage> createState() => _AgentDetailPageState();
}

class _AgentDetailPageState extends State<AgentDetailPage> {
  final ScrollController _scrollController = ScrollController();
  dynamic userRole = '';

  @override
  void initState() {
    super.initState();
    getUserType();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void getUserType() async {
    userRole = await OfflineStorage().getUserType();
    print("UserRole: " + userRole);
  }

  void _onScroll() {
    if (_isBottom) {
      final currentPeriod = context
          .read<AgentManagementBloc>()
          .state
          .selectedSalesHistoryPeriod;
      context.read<AgentManagementBloc>().add(
        LoadSaleHistoryEvent(
          period: currentPeriod,
          limit: context.read<AgentManagementBloc>().state.limit,
          offset:
              context.read<AgentManagementBloc>().state.offset +
              context.read<AgentManagementBloc>().state.limit,
        ),
      );
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9); // Trigger at 90% scroll
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(subtitle: widget.agentName),
      body: BlocConsumer<AgentManagementBloc, AgentManagementState>(
        listener: (context, state) {},
        builder: (context, state) {
          final agentSaleDataProvider = AgentSaleDataProvider(
            state: state,
            context: context,
          );

          final agentSaleHistoryDataProvider = AgentSaleHistoryDataProvider(
            state: state,
            context: context,
          );

          return RefreshIndicator(
            onRefresh: () async {
              context.read<AgentManagementBloc>().add(
                LoadAgentDetailsInitialEvent(agentId: widget.agentId),
              );
            },
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Header Card
                    !widget.isCurrentUser
                        ? AgentHeader(agentName: widget.agentName)
                        : SizedBox.shrink(),

                    !widget.isCurrentUser
                        ? const SizedBox(height: 20)
                        : SizedBox.shrink(),

                    /* // Total Packages Sold Card
                    TotalCard(
                      title: 'Total Packages Sold',
                      count: '10',
                      icon: Icons.inventory_2_outlined,
                      backgroundColor: const Color(0xFFE8F0FE),
                    ),
    
                    const SizedBox(height: 8),
    
                    // Total Sales Card
                    TotalCard(
                      title: 'Total Sales',
                      count: '204 SAR',
                      icon: Icons.attach_money,
                      backgroundColor: const Color(0xFFE8F5E9),
                    ), */
                    const SizedBox(height: 20),

                    // Sales Overview Card
                    SalesOverviewCard(dataProvider: agentSaleDataProvider),

                    const SizedBox(height: 20),

                    // Sales History Card
                    SoldPackagesHistoryCard(
                      userType: userRole,
                      dataProvider: agentSaleHistoryDataProvider,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
