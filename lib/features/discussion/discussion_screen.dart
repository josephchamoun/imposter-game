import 'package:flutter/material.dart';
import '../../models/player.dart';

class DiscussionScreen extends StatefulWidget {
  const DiscussionScreen({super.key});

  @override
  State<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends State<DiscussionScreen> {
  late List<Player> players;
  late List<String> turns;
  int currentTurn = 0;
  bool get isLastTurn => currentTurn == turns.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    players = List<Player>.from(args['players']);

    turns = _generateTurns(players);
  }

  @override
  Widget build(BuildContext context) {
    final text = turns[currentTurn];

    return Scaffold(
      appBar: AppBar(title: const Text('Discussion')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            if (isLastTurn == false) ...[
              const SizedBox(height: 40),
              ElevatedButton(onPressed: _nextTurn, child: const Text('Next')),
            ],
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/guess',
                  arguments: {'players': players},
                );
              },
              child: const Text('Guess'),
            ),
          ],
        ),
      ),
    );
  }

  void _nextTurn() {
    if (currentTurn < turns.length - 1) {
      setState(() {
        currentTurn++;
      });
    }
  }

  List<String> _generateTurns(List<Player> players) {
    final shuffled = List<Player>.from(players)..shuffle();

    List<String> result = [];

    for (int i = 0; i < shuffled.length - 1; i++) {
      result.add('${shuffled[i].name} ask ${shuffled[i + 1].name}');
    }

    // Add one random ask at the end
    result.add('Random ask 🤔');

    return result;
  }
}
