import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

/// PrinterService: scans, connects and prints using flutter_blue_plus + esc_pos_utils
class PrinterService {
  BluetoothDevice? _selectedDevice;
  BluetoothCharacteristic? _writeCharacteristic;
  StreamSubscription? _scanSubscription;

  /// Request necessary Bluetooth permissions
  Future<bool> requestPermissions() async {
    // For Android 12+ (API 31+)
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location, // Required for scanning
    ].request();

    return statuses[Permission.bluetoothScan]?.isGranted == true &&
        statuses[Permission.bluetoothConnect]?.isGranted == true &&
        statuses[Permission.location]?.isGranted == true;
  }

  /// Scan for paired Bluetooth devices
  Future<List<BluetoothDevice>> scan() async {
    try {
      // Request permissions first
      bool hasPermission = await requestPermissions();
      if (!hasPermission) {
        throw Exception('Bluetooth permissions not granted');
      }

      // Check if Bluetooth is supported
      if (await FlutterBluePlus.isSupported == false) {
        throw Exception('Bluetooth is not supported by this device');
      }

      // Check if Bluetooth is enabled
      var adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        throw Exception(
          'Bluetooth is not enabled. Please enable it in settings.',
        );
      }

      final devices = <BluetoothDevice>[];
      final deviceIds = <String>{};

      // Get system devices (bonded/paired devices)
      final systemDevices = await FlutterBluePlus.systemDevices([]);
      for (var device in systemDevices) {
        if (!deviceIds.contains(device.remoteId.str)) {
          final name = device.platformName.toLowerCase();
          // Filter for likely printer devices
          if (name.contains('printer') ||
              name.contains('pos') ||
              name.contains('rpp') ||
              name.contains('58mm') ||
              device.platformName.isNotEmpty) {
            devices.add(device);
            deviceIds.add(device.remoteId.str);
          }
        }
      }

      // Start scanning for nearby devices (4 seconds)
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (var result in results) {
          if (!deviceIds.contains(result.device.remoteId.str)) {
            final name = result.device.platformName.toLowerCase();
            // Filter for likely printer devices
            if (name.isNotEmpty &&
                (name.contains('printer') ||
                    name.contains('pos') ||
                    name.contains('rpp') ||
                    name.contains('58mm') ||
                    name.contains('thermal'))) {
              devices.add(result.device);
              deviceIds.add(result.device.remoteId.str);
            }
          }
        }
      });

      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));

      // Wait for scan to complete
      await Future.delayed(const Duration(seconds: 5));
      await _scanSubscription?.cancel();

      return devices;
    } catch (e) {
      print('Error scanning for devices: $e');
      await _scanSubscription?.cancel();
      return [];
    }
  }

  /// Start Bluetooth discovery (returns a stream)
  Stream<ScanResult> startDiscovery() {
    FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
    return FlutterBluePlus.scanResults.expand((results) => results);
  }

  /// Cancel ongoing discovery
  Future<void> cancelDiscovery() async {
    await FlutterBluePlus.stopScan();
    await _scanSubscription?.cancel();
  }

  /// Select a printer device
  void selectPrinter(BluetoothDevice device) {
    _selectedDevice = device;
  }

  /// Connect to the selected printer
  Future<bool> connect() async {
    if (_selectedDevice == null) {
      throw Exception('No printer selected. Call selectPrinter() first.');
    }

    try {
      // Close existing connection if any
      await disconnect();

      // Check if already connected
      var connectionState = await _selectedDevice!.connectionState.first;
      if (connectionState == BluetoothConnectionState.connected) {
        await _discoverServices();
        return true;
      }

      // Connect to the device
      await _selectedDevice!.connect(
        timeout: const Duration(seconds: 15),
        license: License.free,
      );
      print('Connected to ${_selectedDevice!.platformName}');

      // Wait for connection to stabilize
      await Future.delayed(const Duration(milliseconds: 500));

      // Discover services and characteristics
      await _discoverServices();

      return true;
    } catch (e) {
      print('Error connecting to printer: $e');
      return false;
    }
  }

  /// Discover services and find write characteristic
  Future<void> _discoverServices() async {
    if (_selectedDevice == null) return;

    List<BluetoothService> services = await _selectedDevice!.discoverServices();

    // Try to find writable characteristic
    for (var service in services) {
      for (var characteristic in service.characteristics) {
        // Look for writable characteristics
        if (characteristic.properties.write ||
            characteristic.properties.writeWithoutResponse) {
          _writeCharacteristic = characteristic;
          print('Found write characteristic: ${characteristic.uuid}');
          return;
        }
      }
    }

    throw Exception('No writable characteristic found on printer');
  }

  /// Disconnect from printer
  Future<void> disconnect() async {
    if (_selectedDevice != null) {
      try {
        await _selectedDevice!.disconnect();
        _writeCharacteristic = null;
      } catch (e) {
        print('Error disconnecting: $e');
      }
    }
  }

  /// Check if currently connected
  bool get isConnected {
    if (_selectedDevice == null) return false;
    // Note: This returns a stream, we'll use a synchronous check
    return _selectedDevice!.isConnected;
  }

  /// Print a compact POS-style receipt for 58mm paper
  Future<void> printPackage(Package pkg) async {
    if (!isConnected || _writeCharacteristic == null) {
      // Try to connect if not already connected
      bool connected = await connect();
      if (!connected || _writeCharacteristic == null) {
        throw Exception(
          'Failed to connect to printer or find write characteristic',
        );
      }
    }

    try {
      // Load capability profile for the most common printers
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm58, profile);

      List<int> bytes = [];

      // Header
      bytes += generator.text(
        'My Company',
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
      );
      bytes += generator.text(
        'Receipt',
        styles: const PosStyles(align: PosAlign.center),
      );
      bytes += generator.hr();

      // Package success banner
      bytes += generator.text(
        'Package Generated Successfully!',
        styles: const PosStyles(align: PosAlign.center),
      );
      bytes += generator.hr();

      // Main body (compact)
      bytes += generator.row([
        PosColumn(text: 'Name', width: 6, styles: const PosStyles(bold: true)),
        PosColumn(text: pkg.name, width: 6),
      ]);

      bytes += generator.row([
        PosColumn(text: 'Code', width: 6, styles: const PosStyles(bold: true)),
        PosColumn(text: pkg.code, width: 6),
      ]);

      // Additional package details
      bytes += generator.row([
        PosColumn(text: 'Price', width: 6, styles: const PosStyles(bold: true)),
        PosColumn(text: '\${pkg.price}', width: 6),
      ]);

      bytes += generator.hr();

      // Footer
      bytes += generator.text(
        'Thank you!',
        styles: const PosStyles(align: PosAlign.center),
      );

      // Feed paper and cut
      bytes += generator.feed(2);
      bytes += generator.cut();

      // Send to printer in chunks (BLE has MTU limitations, typically 20-512 bytes)
      final data = Uint8List.fromList(bytes);

      // Get the MTU size (default to 20 if not available)
      int mtu = 20;
      try {
        mtu = await _selectedDevice!.mtu.first;
        // Use slightly smaller than MTU to be safe
        mtu = (mtu - 3).clamp(20, 512);
      } catch (e) {
        print('Could not get MTU, using default 20');
      }

      // Send data in chunks
      for (int i = 0; i < data.length; i += mtu) {
        final end = (i + mtu < data.length) ? i + mtu : data.length;
        final chunk = data.sublist(i, end);

        await _writeCharacteristic!.write(
          chunk,
          withoutResponse:
              _writeCharacteristic!.properties.writeWithoutResponse,
        );

        // Small delay between chunks to prevent buffer overflow
        await Future.delayed(const Duration(milliseconds: 50));
      }

      print('Print job sent successfully');
    } catch (e) {
      print('Error printing: $e');
      rethrow;
    }
  }

  /// Dispose resources
  Future<void> dispose() async {
    await cancelDiscovery();
    await disconnect();
  }
}
