import 'package:flutter/material.dart';
import '../config/theme.dart';
import 'routes.dart';

class HApp extends StatelessWidget {
  const HApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'h',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}