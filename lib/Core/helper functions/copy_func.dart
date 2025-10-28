import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Copy {
  void code(BuildContext context, String code) {
    Clipboard.setData(const ClipboardData(text: '977852'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Access code copied!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void copyAllOfPackage(
    BuildContext context,
    String packageName,
    String accessCode,
    String activeTime,
    String validity,
    String link,
    String price,
  ) {
    String fullText =
        'Package Name: $packageName\nAccess Code: $accessCode\nActive Time: $activeTime\nValidity: $validity\nLogin Link: $link\nPrice: $price';

    Clipboard.setData(ClipboardData(text: fullText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All copied!'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
