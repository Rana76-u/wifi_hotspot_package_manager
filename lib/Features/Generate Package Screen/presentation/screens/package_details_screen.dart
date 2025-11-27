import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_bar_code/qr/qr.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/copy_func.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/thermal_printer_service.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/thermal_printer_service_newtest.dart';
import 'package:wifi_hotspot_package_manager/Core/router/custom_router.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_state.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/widgets/info_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';
import 'package:wifi_hotspot_package_manager/Shared/Errors/custom_error_indicators.dart';
import 'package:wifi_hotspot_package_manager/Shared/Loading%20Indicators/custom_loading_indicators.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_appbar.dart';
import 'package:permission_handler/permission_handler.dart';

class PackageDetailsScreen extends StatelessWidget {
  PackageDetailsScreen({super.key});

  final ThermalPrinterService printerService = ThermalPrinterService();
  final ThermalPrinterServiceNewTest printerServiceNewTest =
      ThermalPrinterServiceNewTest();

  Future<void> _handlePrint(BuildContext context, Package package) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await printerService.printPackage(
        name: package.name,
        code: package.code,
        activeTime: package.activeTime.toString(),
        validity: package.validity.toString(),
        loginLink: package.loginLink,
        price: package.price.toString(),
      );

      // Close loading dialog
      if (context.mounted) Navigator.of(context).pop();

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Print job sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (context.mounted) Navigator.of(context).pop();

      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Print failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handlePrintNewTest(
    BuildContext context,
    Package package,
  ) async {
    try {
      // Request permissions FIRST - before showing loading dialog
      final printerService = ThermalPrinterServiceNewTest();
      final hasPermissions = await printerService.requestPermissions();

      if (!hasPermissions) {
        // Show permission denied dialog with instructions
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Permissions Required'),
              content: const Text(
                'This app needs the following permissions to print:\n\n'
                '• Bluetooth (to connect to printer)\n'
                '• Location (required for Bluetooth discovery)\n'
                '• Storage (for print jobs)\n\n'
                'Please enable these permissions in your device settings.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    // Open app settings
                    await openAppSettings();
                  },
                  child: const Text('Open Settings'),
                ),
              ],
            ),
          );
        }
        return;
      }

      // Now show loading indicator
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );
      }

      // Print with permissions already checked
      await printerService.printPackage(
        name: package.name,
        code: package.code,
        activeTime: package.activeTime.toString(),
        validity: package.validity.toString(),
        loginLink: package.loginLink,
        price: package.price.toString(),
      );

      // Close loading dialog
      if (context.mounted) Navigator.of(context).pop();

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Print job sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Close loading dialog if open
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Show detailed error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Print failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }

      debugPrint('Print error details: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PackageGeneratorBloc, PackageGeneratorState>(
      builder: (context, state) {
        return PopScope(
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) {
              context.read<PackageGeneratorBloc>().add(LoadPackageStatsEvent());
            }
          },
          child: Scaffold(
            appBar: CustomAppBar(
              subtitle: 'Package Details',
              onBackButtonPressed: () {
                context.read<PackageGeneratorBloc>().add(
                  LoadPackageStatsEvent(),
                );
                CustomRouter().pop(context);
              },
            ),
            backgroundColor: Colors.white,
            body: SafeArea(
              child: state.isLoadingPackage
                  ? CustomLoadingIndicators().general()
                  : state.isErrorPackage
                  ? CustomErrorIndicators().messageWithRetryButton(
                      message: 'Failed to generate package',
                      buttonText: 'Go Back',
                      onRetry: () {
                        CustomRouter().pop(context);
                      },
                    )
                  : SingleChildScrollView(
                      child: Container(
                        margin: const EdgeInsets.only(
                          left: 16,
                          right: 16,
                          top: 25,
                          bottom: 70,
                        ),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.black, width: 1.5),
                        ),
                        child: Column(
                          children: [
                            // Success Banner
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 20,
                              ),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD1F4E0),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF059669),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Package Generated Successfully!',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF065F46),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // QR Code Container
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.black,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'Scan to Access WiFi',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(height: 16),
                                  // QR Code Placeholder
                                  QRCode(data: state.package!.loginLink),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Package Name
                            InfoCard(
                              label: 'Package Name',
                              value: state.package!.name,
                            ),
                            const SizedBox(height: 12),

                            // Access Code
                            /*Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.black,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Access Code',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Expanded(
                                        flex: 0,
                                        child: Text(
                                          state.package!.code,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Copy().code(context, state.package!.code);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      child: const Icon(
                                        Icons.copy,
                                        size: 20,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            */

                            // Active Time and Validity
                            Row(
                              children: [
                                Expanded(
                                  child: InfoCard(
                                    label: 'Active Time',
                                    value: '${state.package!.activeTime} Days',
                                    valueColor: const Color(0xFF059669),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: InfoCard(
                                    label: 'Validity',
                                    value: '${state.package!.validity} Days',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Login Link
                            InfoCard(
                              label: 'Login Link',
                              value: state.package!.loginLink,
                            ),
                            const SizedBox(height: 12),

                            // Price
                            InfoCard(
                              label: 'Price',
                              value: '${state.package!.price} SAR',
                            ),
                            const SizedBox(height: 16),

                            // Action Buttons
                            Row(
                              children: [
                                // Copy All Button
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Copy().copyAllOfPackage(
                                        context,
                                        state.package!.name,
                                        state.package!.code,
                                        state.package!.activeTime.toString(),
                                        state.package!.validity.toString(),
                                        state.package!.loginLink,
                                        state.package!.price.toString(),
                                      );
                                    },
                                    icon: const Icon(Icons.copy, size: 18),
                                    label: const Text('Copy All'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.black87,
                                      side: const BorderSide(
                                        color: Colors.black26,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Print Button
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      _handlePrint(context, state.package!);
                                    },
                                    icon: const Icon(Icons.print, size: 18),
                                    label: const Text('Print'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.black87,
                                      side: const BorderSide(
                                        color: Colors.black26,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  _handlePrintNewTest(context, state.package!);
                                },
                                icon: const Icon(Icons.print, size: 18),
                                label: const Text('New Print Test'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.black87,
                                  side: const BorderSide(color: Colors.black26),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),
                            // Done Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  context.read<PackageGeneratorBloc>().add(
                                    LoadPackageStatsEvent(),
                                  );
                                  CustomRouter().pop(context);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F172A),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Done',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
      listener: (context, state) {},
    );
  }
}
