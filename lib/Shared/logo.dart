import 'package:flutter/material.dart';

class Logo {
  Widget appbarLogo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.wifi, color: Color(0xFF2196F3), size: 24),
    );
  }
}
