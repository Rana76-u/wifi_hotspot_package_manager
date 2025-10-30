import 'package:flutter/material.dart';

class CustomErrorIndicators {
  Widget general() {
    return const Center(child: Text('Something went wrong'));
  }

  Widget messageWithRetryButton({
    required String message,
    required String buttonText,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message),
          SizedBox(height: 10),
          ElevatedButton(onPressed: onRetry, child: Text(buttonText)),
        ],
      ),
    );
  }
}
