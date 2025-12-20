import 'package:flutter/material.dart';
import '../../models/player.dart';

class GuessScreen extends StatefulWidget {
  // accept optional args directly so callers can pass them either via constructor
  // or via Navigator.arguments (route). This prevents 'word' from being empty
  // when the caller used the constructor route instead of passing arguments.
  const GuessScreen({super.key, this.playersArg, this.wordArg});

  final List<Player>? playersArg;
  final String? wordArg;

  @override
  State<GuessScreen> createState() => _GuessScreenState();
}

class _GuessScreenState extends State<GuessScreen> {
  late List<Player> players;
  Player? selectedPlayer;
  late String word;
  String? resultMessage;
  bool guessed = false; // <-- track if guess was submitted

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Prefer values passed via constructor, otherwise read route arguments.
    if (widget.playersArg != null || widget.wordArg != null) {
      players = widget.playersArg ?? <Player>[];
      word = widget.wordArg ?? '';
      return;
    }

    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args == null) {
      players = <Player>[];
      word = '';
    } else {
      players = List<Player>.from(args['players'] as List<dynamic>);
      word = args['word'] as String? ?? '';
    }
  }

  void _submitGuess() {
    if (selectedPlayer == null) {
      setState(() {
        resultMessage = 'Please select a player to guess.';
      });
      return;
    }

    final correct = selectedPlayer!.isImposter;

    setState(() {
      guessed = true; // <-- now the player has guessed
      resultMessage =
          correct
              ? 'Correct! ${selectedPlayer!.name} was the Imposter 😎'
              : 'Wrong! ${selectedPlayer!.name} was a Regular player';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guess the Imposter')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Tap the player you think is the Imposter:',
              style: TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Grid of players
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 2.5,
                ),
                itemCount: players.length,
                itemBuilder: (context, index) {
                  final player = players[index];
                  final isSelected = selectedPlayer == player;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedPlayer = player;
                        resultMessage = null;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            isSelected ? Colors.blueAccent : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                        boxShadow:
                            isSelected
                                ? [
                                  BoxShadow(
                                    color: Colors.blueAccent.withOpacity(0.5),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                                : [],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        player.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: selectedPlayer != null ? _submitGuess : null,
              child: const Text('Guess'),
            ),

            const SizedBox(height: 20),

            // Show View Results button only after guessing
            if (guessed)
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/result',
                    arguments: {'players': players, 'word': word},
                  );
                },
                child: const Text('View Results'),
              ),

            const SizedBox(height: 20),

            if (resultMessage != null)
              Text(
                resultMessage!,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}
