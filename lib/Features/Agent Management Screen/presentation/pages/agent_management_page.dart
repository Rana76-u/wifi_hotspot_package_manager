import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/widgets/header_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_appbar.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/widgets/agent_list_card.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_snackbar.dart';

class AgentManagementScreen extends StatelessWidget {
  const AgentManagementScreen({super.key});

  Future<void> _onRefresh(BuildContext context) async {
    context.read<AgentManagementBloc>().add(LoadAgentsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(subtitle: 'Agents'),
      backgroundColor: const Color(0xFFF5F5FF),
      body: BlocConsumer<AgentManagementBloc, AgentManagementState>(
        listener: (context, state) {
          if (state.isErrorAgents) {
            CustomSnackBar.show(
              context: context,
              message: 'Failed to load agents',
              type: SnackBarType.failure,
            );
          }

          if (state.agentDeletingError.isNotEmpty) {
            CustomSnackBar.show(
              context: context,
              message: 'Failed to delete agent. Please try again.',
              type: SnackBarType.failure,
            );
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => _onRefresh(context),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Card
                    AgentManagementScreenHeaderCard(state: state),
                    const SizedBox(height: 24),
                    // Agent List Card
                    AgentListCard(state: state),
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
