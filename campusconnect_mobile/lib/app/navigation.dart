import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void redirectToLogin() {
  final context = navigatorKey.currentContext;
  if (context != null) {
    GoRouter.of(context).go('/login');
  }
}
