import 'package:flutter/material.dart';
import 'routes.dart';
import '../theme/app_theme.dart';

class ImposterApp extends StatelessWidget {
  const ImposterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Imposter Game',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routes: appRoutes,
      initialRoute: '/',
    );
  }
}
