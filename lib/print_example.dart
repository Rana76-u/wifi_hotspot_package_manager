import 'package:flutter/material.dart';
import 'package:bluetooth_print_plus/bluetooth_print_plus.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Core/router/custom_router.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_event.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_bottom_nav.dart';
import 'package:wifi_hotspot_package_manager/command_tool.dart';

class PrintReceipt extends StatefulWidget {
  final Package package;
  const PrintReceipt({super.key, required this.package});

  @override
  State<PrintReceipt> createState() => _PrintReceiptState();
}

class _PrintReceiptState extends State<PrintReceipt> {
  BluetoothDevice? _device;
  late StreamSubscription<bool> _isScanningSubscription;
  late StreamSubscription<BlueState> _blueStateSubscription;
  late StreamSubscription<ConnectState> _connectStateSubscription;
  late StreamSubscription<Uint8List> _receivedDataSubscription;
  late StreamSubscription<List<BluetoothDevice>> _scanResultsSubscription;
  List<BluetoothDevice> _scanResults = [];
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    initBluetoothPrintPlusListen();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (BluetoothPrintPlus.isBlueOn && !BluetoothPrintPlus.isScanningNow) {
        onScanPressed();
      }
    });
  }

  @override
  void deactivate() {
    super.deactivate();
    _disconnect();
  }

  void _disconnect() async {
    await BluetoothPrintPlus.disconnect();
  }

  @override
  void dispose() {
    super.dispose();
    _disconnect();
    _isScanningSubscription.cancel();
    _blueStateSubscription.cancel();
    _connectStateSubscription.cancel();
    _receivedDataSubscription.cancel();
    _scanResultsSubscription.cancel();
    _scanResults.clear();
  }

  Future<void> initBluetoothPrintPlusListen() async {
    /// listen scanResults
    _scanResultsSubscription = BluetoothPrintPlus.scanResults.listen((event) {
      if (mounted) {
        setState(() {
          _scanResults = event;
        });
      }
    });

    /// listen isScanning
    _isScanningSubscription = BluetoothPrintPlus.isScanning.listen((event) {
      print('********** isScanning: $event **********');
      if (mounted) {
        setState(() {});
      }
    });

    /// listen blue state
    _blueStateSubscription = BluetoothPrintPlus.blueState.listen((event) {
      print('********** blueState change: $event **********');
      if (mounted) {
        setState(() {});
      }
      // If bluetooth is currently on and we're not scanning, start scan
      if (BluetoothPrintPlus.isBlueOn && !BluetoothPrintPlus.isScanningNow) {
        onScanPressed();
      }
    });

    /// listen connect state
    _connectStateSubscription = BluetoothPrintPlus.connectState.listen((
      event,
    ) async {
      print('********** connectState change: $event **********');

      switch (event) {
        case ConnectState.connected:
          if (_device == null) return;

          bool printedOk = false;
          try {
            Uint8List? cmd = await CommandTool.wifiPackageReceiptCmd(
              widget.package,
            );
            await BluetoothPrintPlus.write(cmd);
            printedOk = true;
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Print failed: $e')));
            }
          } finally {
            _disconnect();
            if (mounted) {
              setState(() {
                _isBusy = false;
              });
              if (printedOk) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Printed successfully'),
                    backgroundColor: Colors.green,
                  ),
                );

                context.read<PackageGeneratorBloc>().add(
                  LoadPackageStatsEvent(),
                );
                CustomRouter().goto(context, CustomBottomNav(initialIndex: 0));
              }
            }
          }
          break;

        case ConnectState.disconnected:
          if (mounted) {
            setState(() {
              _device = null;
              _isBusy = false;
            });
          }
          break;
      }
    });

    /// listen received data
    _receivedDataSubscription = BluetoothPrintPlus.receivedData.listen((data) {
      print('********** received data: $data **********');

      /// do something...
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Print Receipt'),
        actions: [if (BluetoothPrintPlus.isBlueOn) buildScanButton(context)],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            BluetoothPrintPlus.isBlueOn
                ? SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            "Devices Found",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 19,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        ListView(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          children: _scanResults
                              .map(
                                (device) => Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  margin: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          device.name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      OutlinedButton(
                                        onPressed: () async {
                                          if (mounted) {
                                            setState(() {
                                              _isBusy = true;
                                            });
                                          }
                                          _device = device;
                                          try {
                                            await BluetoothPrintPlus.connect(
                                              device,
                                            );
                                          } catch (e) {
                                            if (mounted) {
                                              setState(() {
                                                _isBusy = false;
                                              });
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Connection failed: $e',
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        },
                                        child: const Text("connect"),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  )
                : buildBlueOffWidget(),
            if (_isBusy)
              Positioned.fill(
                child: Container(
                  color: Colors.black45,
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildBlueOffWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bluetooth_disabled, size: 64, color: Colors.red),
          SizedBox(height: 20),
          Text(
            "Bluetooth is turned off",
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: Colors.red,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              "Please enable Bluetooth from your device settings to scan and connect to printers",
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildScanButton(BuildContext context) {
    if (BluetoothPrintPlus.isScanningNow) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: ElevatedButton(
          onPressed: onStopPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: Row(
            children: [
              Icon(Icons.stop_circle),
              const SizedBox(width: 4),
              Text("Stop Scan"),
            ],
          ),
        ),
      );
    } else {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: ElevatedButton(
          onPressed: onScanPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          child: Row(
            children: [
              Icon(Icons.play_circle),
              const SizedBox(width: 4),
              Text("Start Scan"),
            ],
          ),
        ),
      );
    }
  }

  Future onScanPressed() async {
    try {
      await BluetoothPrintPlus.startScan(timeout: Duration(seconds: 10));
    } catch (e) {
      print("onScanPressed error: $e");
    }
  }

  Future onStopPressed() async {
    try {
      BluetoothPrintPlus.stopScan();
    } catch (e) {
      print("onStopPressed error: $e");
    }
  }
}
