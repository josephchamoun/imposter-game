import 'package:flutter/material.dart';
import 'routes.dart';
import '../theme/app_theme.dart';

class OneOfUsApp extends StatelessWidget {
  const OneOfUsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'One of Us',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routes: appRoutes,
      initialRoute: '/',
    );
  }
}
