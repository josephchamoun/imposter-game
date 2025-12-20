import 'package:flutter/material.dart';
import '../../widgets/big_button.dart';
import '../../widgets/counter_selector.dart';
import '../../widgets/section_title.dart';
import '../../widgets/player_name_input.dart';
import '../../logic/game_engine.dart';
import '../../models/player.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int players = 4;
  int imposters = 1;

  String selectedCategory = 'Animals';
  final List<String> categories = ['Animals', 'Objects', 'Random'];

  final List<TextEditingController> _nameControllers = [];

  @override
  void initState() {
    super.initState();
    _syncNameControllers();
  }

  void _syncNameControllers() {
    while (_nameControllers.length < players) {
      _nameControllers.add(TextEditingController());
    }
    while (_nameControllers.length > players) {
      _nameControllers.removeLast();
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncNameControllers();

    return Scaffold(
      appBar: AppBar(title: const Text('Game Setup')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(text: 'Players'),
            CounterSelector(
              title: 'Number of players',
              value: players,
              onDecrement:
                  players > 3
                      ? () => setState(() {
                        players--;
                        if (imposters >= players) {
                          imposters = players - 1;
                        }
                      })
                      : null,
              onIncrement: () => setState(() => players++),
            ),

            const SectionTitle(text: 'Imposters'),
            CounterSelector(
              title: 'Number of imposters',
              value: imposters,
              onDecrement:
                  imposters > 1 ? () => setState(() => imposters--) : null,
              onIncrement:
                  imposters < players - 1
                      ? () => setState(() => imposters++)
                      : null,
            ),

            const SectionTitle(text: 'Category'),
            Wrap(
              spacing: 8,
              children:
                  categories.map((category) {
                    return ChoiceChip(
                      label: Text(category),
                      selected: selectedCategory == category,
                      onSelected: (_) {
                        setState(() => selectedCategory = category);
                      },
                    );
                  }).toList(),
            ),

            const SectionTitle(text: 'Player Names'),
            ...List.generate(players, (index) {
              return PlayerNameInput(
                index: index,
                controller: _nameControllers[index],
              );
            }),

            const SizedBox(height: 24),

            BigButton(text: 'START ROUND', onPressed: _startGame),
          ],
        ),
      ),
    );
  }

  void _startGame() {
    final names = _nameControllers.map((c) => c.text.trim()).toList();

    if (names.any((name) => name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter all player names')),
      );
      return;
    }

    // Next step: pass data to game engine & reveal screen

    final List<Player> players = GameEngine.createPlayers(
      names: names,
      imposters: imposters,
      category: selectedCategory,
    );

    Navigator.pushNamed(context, '/reveal', arguments: {'players': players});
  }
}
