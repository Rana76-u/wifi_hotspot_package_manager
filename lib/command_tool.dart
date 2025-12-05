import 'dart:typed_data';

import 'package:bluetooth_print_plus/bluetooth_print_plus.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

/// CommandTool
class CommandTool {
  static final tscCommand = TscCommand();
  static final cpclCommand = CpclCommand();
  static final escCommand = EscCommand();

  /// tscSelfTestCmd
  static Future<Uint8List?> tscSelfTestCmd() async {
    await tscCommand.cleanCommand();
    await tscCommand.selfTest();
    final cmd = await tscCommand.getCommand();
    return cmd;
  }

  /// tscImageCmd
  static Future<Uint8List?> tscImageCmd(Uint8List image) async {
    await tscCommand.cleanCommand();
    await tscCommand.size(width: 76, height: 130);
    await tscCommand.cls(); // most after size
    await tscCommand.image(image: image, x: 50, y: 60);
    await tscCommand.print(1);
    final cmd = await tscCommand.getCommand();
    return cmd;
  }

  /// tscTemplateCmd
  static Future<Uint8List?> tscTemplateCmd() async {
    await tscCommand.cleanCommand();
    await tscCommand.size(width: 76, height: 130);
    await tscCommand.cls(); // most after size
    await tscCommand.speed(8);
    await tscCommand.density(8);
    await tscCommand.text(content: "莫听穿林打叶声，何妨吟啸且徐行。", x: 10, y: 10);
    await tscCommand.text(
      content: "竹杖芒鞋轻胜马，谁怕？",
      x: 10,
      y: 60,
      xMulti: 2,
      yMulti: 2,
    );
    await tscCommand.text(
      content: "一蓑烟雨任平生。",
      x: 10,
      y: 170,
      xMulti: 3,
      yMulti: 3,
    );
    await tscCommand.qrCode(
      // content: "料峭春风吹酒醒，微冷，山头斜照却相迎。",
      content: "28938928",
      x: 50,
      y: 350,
      cellWidth: 3,
    );
    await tscCommand.qrCode(
      // content: "回首向来萧瑟处，归去，也无风雨也无晴。",
      content: "28938928",
      x: 50,
      y: 500,
    );
    await tscCommand.barCode(content: "123456789", x: 200, y: 350);
    await tscCommand.print(1);
    final cmd = await tscCommand.getCommand();
    return cmd;
  }

  /// cpclImageCmd
  static Future<Uint8List?> cpclImageCmd(Uint8List image) async {
    await cpclCommand.cleanCommand();
    await cpclCommand.size(width: 76 * 8, height: 76 * 8);
    await cpclCommand.image(image: image, x: 10, y: 10);
    await cpclCommand
        .form(); // After printing is complete, locate it at the top of the next page.
    await cpclCommand.print();
    final cmd = await cpclCommand.getCommand();
    return cmd;
  }

  /// cpclTemplateCmd
  static Future<Uint8List?> cpclTemplateCmd() async {
    await cpclCommand.cleanCommand();
    await cpclCommand.size(width: 76 * 8, height: 76 * 8);
    await cpclCommand.qrCode(content: "12345678", x: 10, y: 10, width: 8);
    await cpclCommand.barCode(content: "12345678", x: 10, y: 190);
    await cpclCommand.text(content: "日啖荔枝三百颗", x: 10, y: 300);
    await cpclCommand.text(
      content: "不辞长作岭南人",
      x: 10,
      y: 330,
      bold: true,
      xMulti: 2,
      yMulti: 2,
    );
    await cpclCommand.line(x: 300, y: 100, endX: 360, endY: 500);
    await cpclCommand
        .form(); // After printing is complete, locate it at the top of the next page.
    await cpclCommand.print();
    final cmd = await cpclCommand.getCommand();
    return cmd;
  }

  /// escImageCmd
  static Future<Uint8List?> escImageCmd(Uint8List image) async {
    await escCommand.cleanCommand();
    await escCommand.print();
    await escCommand.image(image: image);
    await escCommand.print();
    final cmd = await escCommand.getCommand();
    return cmd;
  }

  static Future<Uint8List?> escTemplateCmd() async {
    await escCommand.cleanCommand();
    await escCommand.print(feedLines: 1);
    await escCommand.newline();
    await escCommand.text(content: "hello world");
    await escCommand.newline();
    await escCommand.text(
      content: "hello flutter",
      alignment: Alignment.center,
      style: EscTextStyle.underline,
      fontSize: EscFontSize.size3,
    );
    await escCommand.newline();
    await escCommand.code128(content: "123456");
    await escCommand.newline();
    await escCommand.qrCode(
      content: "this is qrcode",
      size: 6,
      alignment: Alignment.center,
    );
    await escCommand.print(feedLines: 2);
    final cmd = await escCommand.getCommand();
    return cmd;
  }

  static Future<Uint8List?> wifiPackageReceiptCmd(Package package) async {
    await escCommand.cleanCommand();

    // Header
    await escCommand.newline();
    await escCommand.text(
      content: "WiFi Access Receipt",
      alignment: Alignment.center,
      style: EscTextStyle.bold,
      fontSize: EscFontSize.size2,
    );
    await escCommand.newline();

    // Divider
    await escCommand.text(
      content: "================================",
      alignment: Alignment.center,
    );
    await escCommand.newline();

    // QR Code
    await escCommand.text(
      content: "Scan to Connect",
      alignment: Alignment.center,
      fontSize: EscFontSize.size1,
    );
    await escCommand.newline();
    await escCommand.qrCode(content: package.loginLink);
    await escCommand.newline();

    // Divider
    await escCommand.text(
      content: "================================",
      alignment: Alignment.center,
    );
    await escCommand.newline();

    // Package Details
    await escCommand.text(
      content: "PACKAGE DETAILS",
      alignment: Alignment.center,
      style: EscTextStyle.bold,
    );
    await escCommand.newline();

    // Package Name
    await escCommand.text(content: "Package Name:");
    await escCommand.text(
      content: package.name,
      style: EscTextStyle.bold,
      fontSize: EscFontSize.size1,
    );
    await escCommand.newline();

    // Access Code - Bigger & Bolder
    await escCommand.newline();
    await escCommand.text(content: "Access Code:", alignment: Alignment.center);
    await escCommand.text(
      content: package.code,
      alignment: Alignment.center,
      style: EscTextStyle.bold,
      fontSize: EscFontSize.size3,
    );
    await escCommand.newline();
    await escCommand.newline();

    // Active Time
    await escCommand.text(content: "Active Time:");
    await escCommand.text(
      content: "${package.activeTime} Days",
      style: EscTextStyle.bold,
    );
    await escCommand.newline();

    // Validity
    await escCommand.text(content: "Validity:");
    await escCommand.text(
      content: "${package.validity} Days",
      style: EscTextStyle.bold,
    );
    await escCommand.newline();

    // Price
    await escCommand.text(content: "Price:");
    await escCommand.text(
      content: "${package.price} SAR",
      style: EscTextStyle.bold,
      fontSize: EscFontSize.size2,
    );
    await escCommand.newline();

    // Divider
    await escCommand.text(
      content: "--------------------------------",
      alignment: Alignment.center,
    );
    await escCommand.newline();

    // Login Link
    await escCommand.text(content: "Login Link:", alignment: Alignment.center);
    await escCommand.text(
      content: package.loginLink,
      alignment: Alignment.center,
    );
    await escCommand.newline();

    // Footer
    await escCommand.text(
      content: "================================",
      alignment: Alignment.center,
    );
    await escCommand.newline();
    await escCommand.text(
      content: "Thank you for your purchase!",
      alignment: Alignment.center,
      style: EscTextStyle.bold,
    );
    await escCommand.newline();
    await escCommand.text(
      content: DateTime.now().toString().split('.')[0],
      alignment: Alignment.center,
    );

    // Feed paper
    await escCommand.print(feedLines: 3);

    final cmd = await escCommand.getCommand();
    return cmd;
  }
}
