import 'package:flutter/material.dart';

class LiteLoadingIndicator extends StatefulWidget {
  final double? width;
  final double? height;

  const LiteLoadingIndicator({super.key, this.width, this.height});

  @override
  State<LiteLoadingIndicator> createState() => _LiteLoadingIndicatorState();
}

class _LiteLoadingIndicatorState extends State<LiteLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(child: _buildSimpleIndicator());
  }

  Widget _buildSimpleIndicator() {
    return SizedBox(
      width: widget.width ?? 50,
      height: widget.height ?? 50,
      child: CircularProgressIndicator(
        strokeWidth: 3,
        valueColor: AlwaysStoppedAnimation<Color>(
          Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}
