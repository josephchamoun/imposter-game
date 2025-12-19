import 'package:flutter/material.dart';
import 'routes.dart';

class ImposterApp extends StatelessWidget {
  const ImposterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Imposter Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      routes: appRoutes,
      initialRoute: '/',
    );
  }
}
