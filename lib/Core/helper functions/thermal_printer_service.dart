import 'package:flutter/material.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;

// Add these dependencies to pubspec.yaml:
// esc_pos_printer: ^4.1.0
// esc_pos_utils: ^1.1.0
// qr_flutter: ^4.1.0
// image: ^4.0.17

class ThermalPrinterService {
  // Print the package information
  Future<void> printPackage({
    required String name,
    required String code,
    required String activeTime,
    required String validity,
    required String loginLink,
    required String price,
  }) async {
    try {
      // Configure for 58mm thermal printer
      const PaperSize paper = PaperSize.mm58;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile);

      // Replace with your printer's IP address
      const String printerIp = '192.168.1.100';
      const int port = 9100;

      final PosPrintResult res = await printer.connect(printerIp, port: port);

      if (res == PosPrintResult.success) {
        // Print using printer methods directly
        await _printReceipt(
          printer,
          name,
          code,
          activeTime,
          validity,
          loginLink,
          price,
        );
        printer.disconnect();
      } else {
        throw Exception('Failed to connect to printer: ${res.msg}');
      }
    } catch (e) {
      debugPrint('Print error: $e');
      rethrow;
    }
  }

  // Print receipt content
  Future<void> _printReceipt(
    NetworkPrinter printer,
    String name,
    String code,
    String activeTime,
    String validity,
    String loginLink,
    String price,
  ) async {
    // Header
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
    printer.hr();

    // Package Information
    printer.text('Package Name', styles: const PosStyles(bold: true));
    printer.text(name);
    printer.feed(1);

    printer.text('Package Code', styles: const PosStyles(bold: true));
    printer.text(code);
    printer.feed(1);

    printer.text('Active Time', styles: const PosStyles(bold: true));
    printer.text(activeTime);
    printer.feed(1);

    printer.text('Validity', styles: const PosStyles(bold: true));
    printer.text(validity);
    printer.feed(1);

    printer.text('Price', styles: const PosStyles(bold: true));
    printer.text('৳ $price');
    printer.feed(1);

    printer.hr();

    // Generate and print QR code
    final qrImage = await _generateQRImage(loginLink);
    if (qrImage != null) {
      printer.image(qrImage);
      printer.feed(1);
    }

    // Login Link
    printer.text(
      'Login Link:',
      styles: const PosStyles(bold: true, align: PosAlign.center),
    );
    printer.text(
      loginLink,
      styles: const PosStyles(align: PosAlign.center),
      linesAfter: 1,
    );

    printer.hr();
    printer.feed(1);
    printer.text('Thank you!', styles: const PosStyles(align: PosAlign.center));
    printer.feed(2);
    printer.cut();
  }

  // Generate QR code image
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
          eyeStyle: QrEyeStyle(color: const Color(0xFF000000)),
          dataModuleStyle: QrDataModuleStyle(color: const Color(0xFF000000)),
          gapless: true,
        );

        // Create image with appropriate size for 58mm printer (200x200 pixels)
        const picSize = 200.0;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        painter.paint(canvas, const Size(picSize, picSize));
        final picture = recorder.endRecording();
        final uiImg = await picture.toImage(picSize.toInt(), picSize.toInt());
        final byteData = await uiImg.toByteData(format: ui.ImageByteFormat.png);

        if (byteData != null) {
          final buffer = byteData.buffer.asUint8List();
          final decodedImg = img.decodeImage(buffer);
          return decodedImg;
        }
      }
      return null;
    } catch (e) {
      debugPrint('QR generation error: $e');
      return null;
    }
  }
}
