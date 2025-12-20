import 'package:flutter/material.dart';
import '../../widgets/big_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'IMPOSTER',
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Find the imposter among your friends',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 60),
            BigButton(
              text: 'START GAME',
              onPressed: () {
                Navigator.pushNamed(context, '/setup');
              },
            ),
          ],
        ),
      ),
    );
  }
}
