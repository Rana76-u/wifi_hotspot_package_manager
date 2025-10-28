import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';

class StatsCardColorGetter {
  Color getBackground(String packageType) {
    switch (packageType) {
      case "7":
        return const Color(0xFFD4F4DD);
      case "15":
        return const Color(0xFFDBE7FF);
      case "30":
        return const Color(0xFFF3E8FF);
      default:
        return const Color(0xFFFF8A8A);
    }
  }

  Color getIconColor(String packageType) {
    switch (packageType) {
      case "7":
        return const Color(0xFF059669);
      case "15":
        return const Color(0xFF4D7CFE);
      case "30":
        return const Color(0xFF9333EA);
      default:
        return const Color(0xFFEE4B2B);
    }
  }

  Color getFontColor(String packageType) {
    switch (packageType) {
      case "7":
        return Colors.green.shade700;
      case "15":
        return Colors.blue.shade700;
      case "30":
        return Colors.purple.shade800;
      default:
        return Colors.red.shade700;
    }
  }
}
