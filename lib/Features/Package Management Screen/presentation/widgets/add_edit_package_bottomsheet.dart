import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:wifi_hotspot_package_manager/Core/network/apiclient.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_state.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_snackbar.dart';

class AddPackageBottomSheet extends StatefulWidget {
  final Package? package;
  const AddPackageBottomSheet({super.key, this.package});

  @override
  State<AddPackageBottomSheet> createState() => _AddPackageBottomSheetState();
}

class _AddPackageBottomSheetState extends State<AddPackageBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _packageNameController = TextEditingController();
  final _accessCodeController = TextEditingController();
  final _validityController = TextEditingController();
  final _loginLinkController = TextEditingController();
  final _priceController = TextEditingController();

  int _selectedActiveTime = 30;
  List<dynamic> links = [];
  TextEditingController? _loginAutocompleteController;
  FocusNode? _loginAutocompleteFocusNode;

  @override
  void initState() {
    super.initState();
    _loadLinks();
    if (widget.package != null) {
      _packageNameController.text = widget.package!.name;
      _accessCodeController.text = widget.package!.code;
      _validityController.text = widget.package!.validity.toString();
      _loginLinkController.text = widget.package!.loginLink;
      _priceController.text = widget.package!.price.toString();
      _selectedActiveTime = widget.package!.activeTime;
    }
  }

  void _loadLinks() async {
    final apiClient = ApiClient(client: http.Client());

    try {
      final result = await apiClient.request<dynamic>(
        endpoint: 'get_urls',
        method: HttpMethod.get,
      );

      if (result.isSuccess && result.data != null) {
        for (int i = 0; i < result.data!.length; i++) {
          links.add(result.data![i]['url']);
        }
        setState(() {
          // After links load, if the login field is focused and empty, nudge to open options
          if (_loginAutocompleteFocusNode?.hasFocus == true &&
              (_loginAutocompleteController?.text.isEmpty ?? false) &&
              links.isNotEmpty) {
            _loginAutocompleteController!.value = const TextEditingValue(
              text: '\u200B',
              selection: TextSelection.collapsed(offset: 1),
            );
          }
        });
      }
    } catch (e) {
      setState(() {
        links = [];
      });
    }
  }

  @override
  void dispose() {
    _packageNameController.dispose();
    _accessCodeController.dispose();
    _validityController.dispose();
    _loginLinkController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blocState = context.watch<PackageManagementBloc>().state;
    return BlocListener<PackageManagementBloc, PackageManagementState>(
      listenWhen: (previous, current) =>
          previous.isAddingOrUpdatingPackage &&
          !current.isAddingOrUpdatingPackage,
      listener: (context, state) {
        if (state.packageAddingOrUpdatingError.isEmpty) {
          CustomSnackBar.show(
            context: context,
            message: widget.package == null
                ? 'Package added successfully'
                : 'Package updated successfully',
            type: SnackBarType.success,
          );
          Navigator.pop(context);
        } else {
          CustomSnackBar.show(
            context: context,
            message: widget.package == null
                ? 'Failed to add package.\n${state.packageAddingOrUpdatingError}\n Please try again.'
                : 'Failed to update package.\n${state.packageAddingOrUpdatingError}\n Please try again.',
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
        child: SingleChildScrollView(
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
                      Text(
                        widget.package == null
                            ? 'Add New Package'
                            : 'Edit Package',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
                    widget.package != null
                        ? 'Edit the details of the package'
                        : 'Enter the details of the new package',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),

                  // Package Name
                  const Text(
                    'Package Name',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  // Package Name Field
                  TextFormField(
                    controller: _packageNameController,
                    decoration: InputDecoration(
                      hintText: 'e.g. QiS-WiFi',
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

                  // Access Code
                  const Text(
                    'Access Code (Numbers only) *',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  // Access Code Field
                  TextFormField(
                    controller: _accessCodeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Access code is required';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'e.g. 824547',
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

                  // Active Time
                  const Text(
                    'Active Time (Days) *',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  // Active Time Buttons
                  Row(
                    children: [
                      Expanded(child: _buildActiveTimeButton(7)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildActiveTimeButton(15)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildActiveTimeButton(30)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Validity
                  const Text(
                    'Validity (Days) *',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  // Validity Field
                  TextFormField(
                    controller: _validityController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Validity is required';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'e.g. 29',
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

                  // Login Link
                  const Text(
                    'Login Link',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  // Login Link Field
                  Autocomplete<String>(
                    initialValue: _loginLinkController.value,
                    displayStringForOption: (option) => option,
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      final query = textEditingValue.text
                          .replaceAll('\u200B', '')
                          .trim();
                      if (query.isEmpty) {
                        return links.cast<String>();
                      }
                      return links.whereType<String>().where(
                        (url) =>
                            url.toLowerCase().contains(query.toLowerCase()),
                      );
                    },
                    onSelected: (String selection) {
                      // Ensure our existing controller reflects the selection
                      _loginLinkController.text = selection;
                    },
                    optionsViewBuilder:
                        (
                          BuildContext context,
                          AutocompleteOnSelected<String> onSelected,
                          Iterable<String> options,
                        ) {
                          final items = options.toList(growable: false);
                          if (items.isEmpty) return const SizedBox.shrink();
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4,
                              borderRadius: BorderRadius.circular(8),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 240,
                                  minWidth: 280,
                                ),
                                child: ListView.separated(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount: items.length,
                                  separatorBuilder: (_, __) =>
                                      const Divider(height: 1),
                                  itemBuilder: (context, index) {
                                    final option = items[index];
                                    return ListTile(
                                      dense: true,
                                      title: Text(
                                        option,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      onTap: () => onSelected(option),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                    fieldViewBuilder:
                        (
                          BuildContext context,
                          TextEditingController textEditingController,
                          FocusNode focusNode,
                          VoidCallback onFieldSubmitted,
                        ) {
                          // Store refs so we can trigger suggestions after async loads
                          _loginAutocompleteController = textEditingController;
                          _loginAutocompleteFocusNode = focusNode;
                          // Initialize with existing value (defer to next frame to avoid build-phase mutations)
                          if (textEditingController.text !=
                              _loginLinkController.text) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (!mounted) return;
                              if (textEditingController.text !=
                                  _loginLinkController.text) {
                                textEditingController.value =
                                    _loginLinkController.value;
                              }
                            });
                          }

                          return Focus(
                            onFocusChange: (hasFocus) {
                              if (hasFocus) {
                                // If empty, insert a zero-width space to trigger options open (defer to next frame)
                                if (textEditingController.text.isEmpty &&
                                    links.isNotEmpty) {
                                  WidgetsBinding.instance.addPostFrameCallback((
                                    _,
                                  ) {
                                    if (!mounted) return;
                                    if (textEditingController.text.isEmpty) {
                                      textEditingController.value =
                                          const TextEditingValue(
                                            text: '\u200B',
                                            selection: TextSelection.collapsed(
                                              offset: 1,
                                            ),
                                          );
                                    }
                                  });
                                }
                              }
                            },
                            child: TextFormField(
                              controller: textEditingController,
                              focusNode: focusNode,
                              onChanged: (value) {
                                final sanitized = value.replaceAll(
                                  '\u200B',
                                  '',
                                );
                                if (_loginLinkController.text != sanitized) {
                                  _loginLinkController.text = sanitized;
                                }
                              },
                              onFieldSubmitted: (_) => onFieldSubmitted(),
                              decoration: InputDecoration(
                                hintText: 'e.g. http://qiswifi.net',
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
                          );
                        },
                  ),
                  const SizedBox(height: 16),

                  // Price
                  const Text(
                    'Price (SAR) *',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  // Price Field
                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Price is required';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'e.g. 40',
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
                  const SizedBox(height: 24),

                  // Buttons
                  Row(
                    children: [
                      // Cancel Button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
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
                          onPressed: blocState.isAddingOrUpdatingPackage
                              ? null
                              : () {
                                  // Handle add package
                                  if (_formKey.currentState!.validate()) {
                                    // Process the form data
                                    Package package = Package(
                                      id: widget.package?.id,
                                      name: _packageNameController.text,
                                      code: _accessCodeController.text,
                                      activeTime: _selectedActiveTime,
                                      validity: int.parse(
                                        _validityController.text,
                                      ),
                                      price: double.parse(
                                        _priceController.text,
                                      ),
                                      loginLink: _loginLinkController.text,
                                    );

                                    if (widget.package == null) {
                                      context.read<PackageManagementBloc>().add(
                                        AddPackageEvent(package: package),
                                      );
                                    } else {
                                      context.read<PackageManagementBloc>().add(
                                        UpdatePackageEvent(package: package),
                                      );
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: blocState.isAddingOrUpdatingPackage
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  widget.package == null
                                      ? 'Add Package'
                                      : 'Edit Package',
                                ),
                        ),
                      ),
                    ],
                  ),

                  if (blocState.packageAddingOrUpdatingError.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.package == null
                          ? 'Failed to add package. ${blocState.packageAddingOrUpdatingError}. Please try again.'
                          : 'Failed to update package. ${blocState.packageAddingOrUpdatingError}. Please try again.',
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

  Widget _buildActiveTimeButton(int activeTime) {
    final isSelected = _selectedActiveTime == activeTime;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedActiveTime = activeTime;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            '$activeTime Days',
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
