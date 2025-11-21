import 'package:flutter/material.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;
import 'package:permission_handler/permission_handler.dart';

// pubspec.yaml dependencies:
// esc_pos_printer: ^4.1.0
// esc_pos_utils: ^1.1.0
// qr_flutter: ^4.1.0
// image: ^4.0.17
// permission_handler: ^11.0.1

class ThermalPrinterServiceNewTest {
  // Request necessary permissions
  Future<bool> requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location, // Required for Bluetooth device discovery
      Permission.storage, // For saving print jobs/logs if needed
    ].request();

    // Check if all required permissions are granted
    bool allGranted = statuses.values.every((status) => status.isGranted);

    if (!allGranted) {
      debugPrint('Some permissions were denied');
      // Show which permissions were denied
      statuses.forEach((permission, status) {
        if (!status.isGranted) {
          debugPrint('${permission.toString()} was denied');
        }
      });
    }

    return allGranted;
  }

  // Print the package information with enhanced compatibility
  Future<void> printPackage({
    required String name,
    required String code,
    required String activeTime,
    required String validity,
    required String loginLink,
    required String price,
    String? printerIp,
    int port = 9100,
  }) async {
    try {
      // Request permissions first
      bool hasPermissions = await requestPermissions();
      if (!hasPermissions) {
        throw Exception('Required permissions not granted');
      }

      // Configure for 58mm thermal printer with standard settings
      const PaperSize paper = PaperSize.mm58;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile);

      // Use provided IP or default
      final String ip = printerIp ?? '192.168.1.100';

      debugPrint('Attempting to connect to printer at $ip:$port');

      final PosPrintResult res = await printer.connect(
        ip,
        port: port,
        timeout: const Duration(seconds: 5),
      );

      if (res == PosPrintResult.success) {
        debugPrint('Connected to printer successfully');

        // Add small delay for device initialization
        await Future.delayed(const Duration(milliseconds: 500));

        // Print using enhanced method
        await _printReceipt(
          printer,
          name,
          code,
          activeTime,
          validity,
          loginLink,
          price,
        );

        // Ensure print job completes before disconnecting
        await Future.delayed(const Duration(milliseconds: 500));
        printer.disconnect();

        debugPrint('Print job completed');
      } else {
        throw Exception('Failed to connect to printer: ${res.msg}');
      }
    } catch (e) {
      debugPrint('Print error: $e');
      rethrow;
    }
  }

  // Print via Bluetooth (alternative method for handheld POS devices)
  Future<void> printPackageBluetooth({
    required String name,
    required String code,
    required String activeTime,
    required String validity,
    required String loginLink,
    required String price,
    required String deviceAddress, // Bluetooth MAC address
  }) async {
    try {
      // Request permissions first
      bool hasPermissions = await requestPermissions();
      if (!hasPermissions) {
        throw Exception('Required permissions not granted');
      }

      /*       const PaperSize paper = PaperSize.mm58;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile); */

      // Note: For actual Bluetooth printing, you might need a different library
      // like blue_thermal_printer or esc_pos_bluetooth
      debugPrint('Bluetooth printing requires specialized library');
      throw UnimplementedError('Use blue_thermal_printer for Bluetooth');
    } catch (e) {
      debugPrint('Bluetooth print error: $e');
      rethrow;
    }
  }

  // Enhanced print receipt with better formatting for various printers
  Future<void> _printReceipt(
    NetworkPrinter printer,
    String name,
    String code,
    String activeTime,
    String validity,
    String loginLink,
    String price,
  ) async {
    // Initialize printer with reset command
    printer.reset();

    // Header with better spacing
    printer.feed(1);
    printer.text(
      'PACKAGE DETAILS',
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    );
    printer.feed(1);
    printer.hr(ch: '=', len: 32);
    printer.feed(1);

    // Package Information with consistent formatting
    _printField(printer, 'Package Name', name);
    _printField(printer, 'Package Code', code);
    _printField(printer, 'Active Time', activeTime);
    _printField(printer, 'Validity', validity);
    _printField(printer, 'Price', '৳ $price');

    printer.feed(1);
    printer.hr(ch: '-', len: 32);
    printer.feed(1);

    // Generate and print QR code with error handling
    printer.text(
      'Scan QR Code:',
      styles: const PosStyles(bold: true, align: PosAlign.center),
    );
    printer.feed(1);

    final qrImage = await _generateQRImage(loginLink);
    if (qrImage != null) {
      // Center the QR code
      printer.image(qrImage, align: PosAlign.center);
      printer.feed(1);
    } else {
      debugPrint('QR code generation failed, printing link as text');
    }

    // Login Link as fallback
    printer.text(
      'Login Link:',
      styles: const PosStyles(bold: true, align: PosAlign.center),
    );
    printer.feed(1);

    // Word wrap for long URLs
    _printWrappedText(printer, loginLink);

    printer.feed(1);
    printer.hr(ch: '=', len: 32);
    printer.feed(1);

    printer.text(
      'Thank you!',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    printer.feed(2);

    // Cut paper if supported
    printer.cut();
    printer.feed(1);
  }

  // Helper method to print field-value pairs
  void _printField(NetworkPrinter printer, String label, String value) {
    printer.text(label, styles: const PosStyles(bold: true));
    printer.text(value);
    printer.feed(1);
  }

  // Helper method to wrap long text
  void _printWrappedText(
    NetworkPrinter printer,
    String text, {
    int maxWidth = 32,
  }) {
    if (text.length <= maxWidth) {
      printer.text(text, styles: const PosStyles(align: PosAlign.center));
    } else {
      // Split into chunks
      for (int i = 0; i < text.length; i += maxWidth) {
        int end = (i + maxWidth < text.length) ? i + maxWidth : text.length;
        printer.text(
          text.substring(i, end),
          styles: const PosStyles(align: PosAlign.center),
        );
      }
    }
  }

  // Enhanced QR code generation with better error handling
  Future<img.Image?> _generateQRImage(String data) async {
    try {
      final qrValidationResult = QrValidator.validate(
        data: data,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
      );

      if (qrValidationResult.status == QrValidationStatus.valid) {
        final qrCode = qrValidationResult.qrCode!;
        final painter = QrPainter.withQr(
          qr: qrCode,
          color: const Color(0xFF000000),
          emptyColor: const Color(0xFFFFFFFF),
          gapless: true,
        );

        // Optimal size for 58mm printer (adjust if needed)
        const picSize = 200.0;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);

        // White background
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, picSize, picSize),
          Paint()..color = const Color(0xFFFFFFFF),
        );

        painter.paint(canvas, const Size(picSize, picSize));
        final picture = recorder.endRecording();
        final uiImg = await picture.toImage(picSize.toInt(), picSize.toInt());
        final byteData = await uiImg.toByteData(format: ui.ImageByteFormat.png);

        if (byteData != null) {
          final buffer = byteData.buffer.asUint8List();
          final decodedImg = img.decodeImage(buffer);

          if (decodedImg != null) {
            // Convert to high contrast black and white for better printing
            final bwImage = _convertToBlackAndWhite(decodedImg);
            return bwImage;
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('QR generation error: $e');
      return null;
    }
  }

  // Convert image to pure black and white for better thermal printing
  img.Image _convertToBlackAndWhite(img.Image image) {
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final luminance = img.getLuminance(pixel);
        // Threshold at 128 (middle gray)
        final newColor = luminance > 128 ? 0xFFFFFFFF : 0xFF000000;
        image.setPixel(x, y, newColor);
      }
    }
    return image;
  } // Test printer connection

  Future<bool> testConnection(String ip, {int port = 9100}) async {
    try {
      const PaperSize paper = PaperSize.mm58;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile);

      final PosPrintResult res = await printer.connect(
        ip,
        port: port,
        timeout: const Duration(seconds: 3),
      );

      if (res == PosPrintResult.success) {
        printer.text(
          'Test Print',
          styles: const PosStyles(align: PosAlign.center),
        );
        printer.feed(2);
        printer.cut();
        printer.disconnect();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Connection test failed: $e');
      return false;
    }
  }
}
