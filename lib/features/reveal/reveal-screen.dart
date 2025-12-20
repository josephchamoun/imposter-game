import 'package:flutter/material.dart';
import '../../models/player.dart';

class RevealScreen extends StatefulWidget {
  const RevealScreen({super.key});

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  int currentIndex = 0;
  bool revealed = false;

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final List<Player> players = args['players'];

    final player = players[currentIndex];

    return Scaffold(
      appBar: AppBar(title: const Text('Reveal')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                revealed
                    ? _revealText(player)
                    : 'Give the phone to ${player.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    if (!revealed) {
                      revealed = true;
                    } else {
                      revealed = false;
                      currentIndex++;
                      if (currentIndex >= players.length) {
                        Navigator.pushNamed(
                          context,
                          '/discussion',
                          arguments: {'players': players},
                        );
                      }
                    }
                  });
                },
                child: Text(revealed ? 'Next Player' : 'Reveal'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _revealText(Player player) {
    if (player.isImposter) {
      return '${player.name}, you are the IMPOSTER 😈';
    } else {
      return '${player.name}, you are a REGULAR player\n\n'
          'The word is:\n"${player.role}"';
    }
  }
}
