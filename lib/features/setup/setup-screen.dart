import 'package:flutter/material.dart';

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup')),
      body: Center(
        child: ElevatedButton(
          child: const Text('GO TO REVEAL'),
          onPressed: () {
            Navigator.pushNamed(context, '/reveal');
          },
        ),
      ),
    );
  }
}
