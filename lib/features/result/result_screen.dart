import 'package:flutter/material.dart';
import '../../models/player.dart';

class ResultScreen extends StatelessWidget {
  final List<Player> players;
  final String word; // The word used this round

  const ResultScreen({super.key, required this.players, required this.word});

  @override
  Widget build(BuildContext context) {
    // Use the provided word, but fall back to route arguments if empty
    final routeArgs =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final displayWord =
        word.isNotEmpty
            ? word
            : (routeArgs != null && routeArgs['word'] is String
                ? routeArgs['word'] as String
                : '');

    return Scaffold(
      appBar: AppBar(title: const Text('Round Results')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Round Results:',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            if (displayWord.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Word: $displayWord', style: const TextStyle(fontSize: 18)),
            ],
            const SizedBox(height: 20),

            // List of players with role and word
            Expanded(
              child: ListView.builder(
                itemCount: players.length,
                itemBuilder: (context, index) {
                  final player = players[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(
                        player.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        player.isImposter
                            ? 'Role: IMPOSTER 😈'
                            : 'Role: Regular Player\nWord: $displayWord',
                        style: TextStyle(
                          color: player.isImposter ? Colors.red : Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                // Start new round
                Navigator.pushReplacementNamed(
                  context,
                  '/setup',
                  arguments: {
                    'players':
                        players.map((p) => p.name).toList(), // reuse names
                  },
                );
              },
              child: const Text('Start New Round'),
            ),
          ],
        ),
      ),
    );
  }
}
