import 'package:flutter/material.dart';

class CustomRouter {
  void goto(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => screen));
  }

  void pop(BuildContext context) {
    Navigator.of(context).pop();
  }
}
