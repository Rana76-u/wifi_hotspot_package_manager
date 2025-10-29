import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Shared/Loading%20Indicators/lite_loading_indicator.dart';

class CustomLoadingIndicators {
  Widget general() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget lite() {
    return const LiteLoadingIndicator();
  }
}
