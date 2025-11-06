import 'package:flutter/material.dart';

class CustomRouter {
  void goto(BuildContext context, Widget screen, {String? routeName}) {
    if (routeName != null && isCurrentPage(context, routeName)) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => screen,
        settings: RouteSettings(name: routeName),
      ),
    );
  }

  void pop(BuildContext context) {
    Navigator.of(context).pop();
  }

  bool isCurrentPage(BuildContext context, String page) {
    final route = ModalRoute.of(context);
    final currentName = route?.settings.name;
    return currentName == page;
  }
}
