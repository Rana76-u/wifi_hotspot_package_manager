import 'package:flutter/material.dart';

class Logo {
  Widget appbarLogo() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset('assets/images/play_store_512.png', height: 60),
    );
  }
}
