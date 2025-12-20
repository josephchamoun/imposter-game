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

class _SetupScreenState extends State<SetupScreen>
    with SingleTickerProviderStateMixin {
  int players = 4;
  int imposters = 1;

  String selectedCategory = 'Animals';
  final List<String> categories = ['Animals', 'Objects', 'Random'];

  final List<TextEditingController> _nameControllers = [];

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _syncNameControllers();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (var controller in _nameControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _syncNameControllers() {
    while (_nameControllers.length < players) {
      _nameControllers.add(TextEditingController());
    }
    while (_nameControllers.length > players) {
      _nameControllers.removeLast().dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncNameControllers();

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Game Setup',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1a1a2e),
              const Color(0xFF16213e),
              const Color(0xFF0f3460),
            ],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(text: 'Players'),
                  const SizedBox(height: 8),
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
                  const SizedBox(height: 8),
                  CounterSelector(
                    title: 'Number of imposters',
                    value: imposters,
                    onDecrement:
                        imposters > 1
                            ? () => setState(() => imposters--)
                            : null,
                    onIncrement:
                        imposters < players - 1
                            ? () => setState(() => imposters++)
                            : null,
                  ),

                  const SectionTitle(text: 'Category'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        categories.map((category) {
                          final isSelected = selectedCategory == category;
                          return GestureDetector(
                            onTap:
                                () =>
                                    setState(() => selectedCategory = category),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                gradient:
                                    isSelected
                                        ? const LinearGradient(
                                          colors: [
                                            Color(0xFFe94560),
                                            Color(0xFFff6b9d),
                                          ],
                                        )
                                        : null,
                                color:
                                    isSelected
                                        ? null
                                        : Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? const Color(0xFFff6b9d)
                                          : Colors.white.withOpacity(0.1),
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow:
                                    isSelected
                                        ? [
                                          BoxShadow(
                                            color: const Color(
                                              0xFFe94560,
                                            ).withOpacity(0.3),
                                            blurRadius: 15,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                        : null,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getCategoryIcon(category),
                                    color:
                                        isSelected
                                            ? Colors.white
                                            : const Color(0xFFc5c6d0),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    category,
                                    style: TextStyle(
                                      color:
                                          isSelected
                                              ? Colors.white
                                              : const Color(0xFFc5c6d0),
                                      fontWeight:
                                          isSelected
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                  ),

                  const SectionTitle(text: 'Player Names'),
                  const SizedBox(height: 8),
                  ...List.generate(players, (index) {
                    return PlayerNameInput(
                      index: index,
                      controller: _nameControllers[index],
                    );
                  }),

                  const SizedBox(height: 32),

                  BigButton(text: 'START ROUND', onPressed: _startGame),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Animals':
        return Icons.pets_rounded;
      case 'Objects':
        return Icons.category_rounded;
      case 'Random':
        return Icons.shuffle_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  void _startGame() {
    final names = _nameControllers.map((c) => c.text.trim()).toList();

    if (names.any((name) => name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Please enter all player names',
                  style: TextStyle(fontSize: 15),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFFe94560),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    final List<Player> playersList = GameEngine.createPlayers(
      names: names,
      imposters: imposters,
      category: selectedCategory,
    );

    Navigator.pushNamed(
      context,
      '/reveal',
      arguments: {'players': playersList},
    );
  }
}
