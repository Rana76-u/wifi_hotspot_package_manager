import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/printer_service.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

/// Example usage from your UI: implement handlers referenced in your PackageDetailsScreen
class PrintHelpers {
  final PrinterService printerService = PrinterService();

  /// Call when user taps "Print" in your UI
  Future<void> handlePrint(BuildContext context, Package pkg) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // 1) Scan for devices
      final devices = await printerService.scan();

      // Close loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (devices.isEmpty) {
        debugPrint(
          'No paired printers found. Please pair a printer in Bluetooth settings.',
        );
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'No Bluetooth printers found. Please pair a printer.',
            ),
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      // 2) Show device picker if multiple devices found
      final selectedDevice = devices.length == 1
          ? devices.first
          : await _showDevicePicker(context, devices);

      if (selectedDevice == null) {
        messenger.showSnackBar(
          const SnackBar(content: Text('No printer selected')),
        );
        return;
      }

      // Show devices found for debugging
      for (var device in devices) {
        debugPrint('Found: ${device.platformName} - ${device.remoteId}');
      }

      // 3) Select and connect to printer
      printerService.selectPrinter(selectedDevice);

      // Show connecting message
      messenger.showSnackBar(
        SnackBar(
          content: Text('Connecting to ${selectedDevice.platformName}...'),
          duration: const Duration(seconds: 2),
        ),
      );

      final connected = await printerService.connect();
      if (!connected) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Failed to connect to printer'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // 4) Print package
      await printerService.printPackage(pkg);

      messenger.showSnackBar(
        const SnackBar(
          content: Text('✓ Printed successfully'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      // Close loading dialog if still open
      if (context.mounted && Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      debugPrint('Print error: $e');
      messenger.showSnackBar(
        SnackBar(
          content: Text('Print failed: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      // Optional: disconnect after printing
      // await printerService.disconnect();
    }
  }

  /// Show a dialog to let user pick a printer
  Future<dynamic> _showDevicePicker(
    BuildContext context,
    List<dynamic> devices,
  ) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Printer'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: devices.length,
            itemBuilder: (context, index) {
              final device = devices[index];
              return ListTile(
                leading: const Icon(Icons.print),
                title: Text(
                  device.platformName.isNotEmpty
                      ? device.platformName
                      : 'Unknown Device',
                ),
                subtitle: Text(device.remoteId.toString()),
                onTap: () => Navigator.of(context).pop(device),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// A quick test print (New Print Test button)
  Future<void> handlePrintNewTest(BuildContext context) async {
    final testPkg = Package(
      name: 'Test Package',
      code: 'TEST123',
      activeTime: 1,
      validity: 1,
      loginLink: 'https://example.com/wifi',
      price: 10.99,
    );
    await handlePrint(context, testPkg);
  }

  /// Dispose resources when done
  Future<void> dispose() async {
    await printerService.dispose();
  }
}
