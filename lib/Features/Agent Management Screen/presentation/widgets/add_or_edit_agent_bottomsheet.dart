import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:wifi_hotspot_package_manager/Core/network/apiclient.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_state.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/agent.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/agent_performance.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_snackbar.dart';

class AddOrEditAgentBottomSheet extends StatefulWidget {
  final AgentPerformance? agent;
  const AddOrEditAgentBottomSheet({super.key, this.agent});

  @override
  State<AddOrEditAgentBottomSheet> createState() =>
      _AddOrEditAgentBottomSheetState();
}

class _AddOrEditAgentBottomSheetState extends State<AddOrEditAgentBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _agentNameController = TextEditingController();
  final _agentPhoneController = TextEditingController();
  final _agentPasswordController = TextEditingController();
  final _linkController = TextEditingController();
  String role = 'agent';
  bool isLoading = false;
  bool isUserLoadingError = false;
  List<dynamic> links = [];

  @override
  void initState() {
    super.initState();
    if (widget.agent != null) {
      _loadUser();
    }
  }

  @override
  void dispose() {
    _agentNameController.dispose();
    _agentPhoneController.dispose();
    _agentPasswordController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    setState(() {
      isLoading = true;
    });

    final apiClient = ApiClient(client: http.Client());

    try {
      final result = await apiClient.request<dynamic>(
        endpoint: 'get_user_info?p_id=${widget.agent!.id}',
        method: HttpMethod.get,
      );

      if (result.isSuccess && result.data != null) {
        setState(() {
          _agentNameController.text = result.data![0]['name'] ?? '';
          _agentPhoneController.text = result.data![0]['phone'] ?? '';
          _agentPasswordController.text = result.data![0]['password'] ?? '';
          role = result.data![0]['role'];
          links = result.data![0]['links'];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          isUserLoadingError = true;
        });
        // Optionally log or show the error
        if (kDebugMode) {
          print('Error loading user: ${result.error}');
        }
      }
    } finally {
      apiClient.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocState = context.watch<AgentManagementBloc>().state;
    return BlocListener<AgentManagementBloc, AgentManagementState>(
      listenWhen: (previous, current) =>
          previous.isAddingOrUpdatingAgent && !current.isAddingOrUpdatingAgent,
      listener: (context, state) {
        if (state.agentAddingOrUpdatingError.isEmpty) {
          CustomSnackBar.show(
            context: context,
            message: widget.agent == null
                ? 'Agent added successfully'
                : 'Agent details updated successfully',
            type: SnackBarType.success,
          );
          Navigator.pop(context);
        } else {
          CustomSnackBar.show(
            context: context,
            message: widget.agent == null
                ? 'Failed to add agent. Please try again.'
                : 'Failed to update agent. Please try again.',
            type: SnackBarType.failure,
          );
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: isLoading
            ? SizedBox(
                height: MediaQuery.of(context).size.height * 0.5,
                child: const Center(child: CircularProgressIndicator()),
              )
            : isUserLoadingError
            ? const Center(child: Text('Failed to load user details'))
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Page Title & Close Button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Page Title
                            Text(
                              widget.agent == null
                                  ? 'Add New Agent'
                                  : 'Edit Agent Details',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            // Close Button
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // Page Subtitle
                        Text(
                          widget.agent != null
                              ? 'Edit the details of the agent'
                              : 'Enter the details of the new agent',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),

                        // Agent Name
                        const Text(
                          'Agent Name',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Agent Name Field
                        TextFormField(
                          controller: _agentNameController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Name is required';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: 'name',
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Agent Phone
                        const Text(
                          'Agent Phone',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Agent Phone Field
                        TextFormField(
                          controller: _agentPhoneController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Phone number is required';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: 'e.g. 01722222222',
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Agent Password
                        const Text(
                          'Agent Password',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Agent Password Field
                        TextFormField(
                          controller: _agentPasswordController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Password is required';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: 'e.g. 123456',
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Agent Links
                        const Text(
                          'Agent Links',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Agent Links Field
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _linkController,
                                decoration: InputDecoration(
                                  hintText: 'e.g. https://qis.com',
                                  filled: true,
                                  fillColor: Colors.grey[100],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 47.5,
                              child: ElevatedButton(
                                onPressed: () {
                                  if (_linkController.text.trim().isNotEmpty) {
                                    setState(() {
                                      links.add(_linkController.text.trim());
                                      _linkController.clear();
                                    });
                                  }
                                },
                                child: const Text('Add Link'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: links.length,
                          itemBuilder: (context, index) {
                            return Row(
                              children: [
                                Expanded(child: Text(links[index])),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () {
                                    setState(() {
                                      links.removeAt(index);
                                    });
                                  },
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 8),

                        // Buttons
                        Row(
                          children: [
                            // Cancel Button
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  side: const BorderSide(color: Colors.grey),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Add Package Button
                            Expanded(
                              child: ElevatedButton(
                                onPressed: blocState.isAddingOrUpdatingAgent
                                    ? null
                                    : () {
                                        // Handle add package
                                        if (_formKey.currentState!.validate()) {
                                          // Process the form data
                                          Agent agent = Agent(
                                            id: widget.agent?.id ?? '',
                                            name: _agentNameController.text,
                                            phone: _agentPhoneController.text,
                                            password:
                                                _agentPasswordController.text,
                                            role: 'agent',
                                            links: links,
                                          );

                                          if (widget.agent == null) {
                                            context
                                                .read<AgentManagementBloc>()
                                                .add(
                                                  AddAgentEvent(agent: agent),
                                                );
                                          } else {
                                            context
                                                .read<AgentManagementBloc>()
                                                .add(
                                                  UpdateAgentEvent(
                                                    agent: agent,
                                                  ),
                                                );
                                          }
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: blocState.isAddingOrUpdatingAgent
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        widget.agent == null
                                            ? 'Add Agent'
                                            : 'Edit Agent',
                                      ),
                              ),
                            ),
                          ],
                        ),

                        if (blocState
                            .agentAddingOrUpdatingError
                            .isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            widget.agent == null
                                ? 'Failed to add agent. ${blocState.agentAddingOrUpdatingError}. Please try again.'
                                : 'Failed to update agent. ${blocState.agentAddingOrUpdatingError}. Please try again.',
                            style: const TextStyle(
                              color: Colors.red,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],

                        // Space
                        const SizedBox(height: 75),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
