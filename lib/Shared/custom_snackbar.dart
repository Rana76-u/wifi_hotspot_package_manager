import 'package:flutter/material.dart';

// --- SnackBar Type Definition ---
// Defines the style for the custom snackbar.
enum SnackBarType { success, failure, warning, message }

// --- Custom SnackBar Utility Class ---
// A utility class to easily show different types of themed SnackBars.
class CustomSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    required SnackBarType type,
    Duration duration = const Duration(milliseconds: 2500),
  }) {
    final theme = Theme.of(context);

    Color backgroundColor;

    // Determine colors, icon, and title based on the SnackBarType
    switch (type) {
      case SnackBarType.success:
        backgroundColor = Colors.green.shade600;
        break;
      case SnackBarType.failure:
        backgroundColor = Colors.red.shade600;
        break;
      case SnackBarType.warning:
        backgroundColor = Colors.amber.shade700;
        break;
      case SnackBarType.message:
        backgroundColor = theme.colorScheme.primary;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration,
      ),
    );
  }
}
