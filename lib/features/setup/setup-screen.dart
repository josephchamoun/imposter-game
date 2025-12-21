import 'package:flutter/material.dart';
import '../../widgets/big_button.dart';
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
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () {
            // Navigate to a specific route instead of popping.
            // Replace '/targetRoute' with the route you want.
            Navigator.pushNamed(context, '/');
            // Alternatives:
            // Navigator.pushReplacementNamed(context, '/targetRoute');
            // Navigator.pushNamedAndRemoveUntil(context, '/targetRoute', (r) => false);
          },
        ),
        title: const Text(
          'Game Setup',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(text: 'Players'),
                  const SizedBox(height: 6),
                  _buildCompactCounter(
                    title: 'Number of players',
                    value: players,
                    onDecrement:
                        players > 3
                            ? () => setState(() {
                              players--;
                              if (imposters >= (players) / 2) {
                                imposters =
                                    players % 2 == 0
                                        ? ((players / 2) - 1).toInt()
                                        : (players / 2).floor();
                              }
                            })
                            : null,
                    onIncrement: () => setState(() => players++),
                  ),
                  const SizedBox(height: 16),

                  const SectionTitle(text: 'Imposters'),
                  const SizedBox(height: 6),
                  _buildCompactCounter(
                    title: 'Number of imposters',
                    value: imposters,
                    onDecrement:
                        imposters > 1
                            ? () => setState(() => imposters--)
                            : null,
                    onIncrement:
                        players % 2 == 0
                            ? (imposters < (players / 2) - 1
                                ? () => setState(() => imposters++)
                                : null)
                            : (imposters < (players / 2).floor()
                                ? () => setState(() => imposters++)
                                : null),
                  ),
                  const SizedBox(height: 16),

                  const SectionTitle(text: 'Category'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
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
                                horizontal: 16,
                                vertical: 10,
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
                                borderRadius: BorderRadius.circular(10),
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
                                            blurRadius: 12,
                                            spreadRadius: 1,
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
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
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
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 16),

                  const SectionTitle(text: 'Player Names'),
                  const SizedBox(height: 6),
                  ...List.generate(players, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: PlayerNameInput(
                        index: index,
                        controller: _nameControllers[index],
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  BigButton(text: 'START ROUND', onPressed: _startGame),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactCounter({
    required String title,
    required int value,
    required VoidCallback? onDecrement,
    required VoidCallback? onIncrement,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFFc5c6d0),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildCounterButton(
                icon: Icons.remove_rounded,
                onPressed: onDecrement,
              ),
              Container(
                constraints: const BoxConstraints(minWidth: 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  value.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildCounterButton(
                icon: Icons.add_rounded,
                onPressed: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCounterButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient:
                onPressed != null
                    ? const LinearGradient(
                      colors: [Color(0xFFe94560), Color(0xFFff6b9d)],
                    )
                    : null,
            color: onPressed == null ? Colors.white.withOpacity(0.1) : null,
            borderRadius: BorderRadius.circular(8),
            boxShadow:
                onPressed != null
                    ? [
                      BoxShadow(
                        color: const Color(0xFFe94560).withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                    ]
                    : null,
          ),
          child: Icon(
            icon,
            color:
                onPressed != null
                    ? Colors.white
                    : Colors.white.withOpacity(0.3),
            size: 20,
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
                  style: TextStyle(fontSize: 14),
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
