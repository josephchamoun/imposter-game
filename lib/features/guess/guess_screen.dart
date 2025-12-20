import 'package:flutter/material.dart';
import '../../models/player.dart';

class GuessScreen extends StatefulWidget {
  const GuessScreen({super.key, this.playersArg, this.wordArg});

  final List<Player>? playersArg;
  final String? wordArg;

  @override
  State<GuessScreen> createState() => _GuessScreenState();
}

class _GuessScreenState extends State<GuessScreen>
    with SingleTickerProviderStateMixin {
  late List<Player> players;
  Player? selectedPlayer;
  late String word;
  String? resultMessage;
  bool guessed = false;
  bool isCorrect = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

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
  void didChangeDependencies() {
    super.didChangeDependencies();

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

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _submitGuess() {
    if (selectedPlayer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Please select a player first')),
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

    final correct = selectedPlayer!.isImposter;

    setState(() {
      guessed = true;
      isCorrect = correct;
      resultMessage =
          correct
              ? 'Correct! ${selectedPlayer!.name} was the Imposter 😎'
              : 'Wrong! ${selectedPlayer!.name} was a Regular player';
    });
  }

  @override
  Widget build(BuildContext context) {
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
          'Guess the Imposter',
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
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Header with detective icon
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFe94560), Color(0xFFff6b9d)],
                            ),
                          ),
                          child: const Icon(
                            Icons.search_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Text(
                            'Who is the Imposter?',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Grid of players
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 2.2,
                          ),
                      itemCount: players.length,
                      itemBuilder: (context, index) {
                        final player = players[index];
                        final isSelected = selectedPlayer == player;

                        return GestureDetector(
                          onTap:
                              guessed
                                  ? null
                                  : () {
                                    setState(() {
                                      selectedPlayer = player;
                                      resultMessage = null;
                                    });
                                  },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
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
                              borderRadius: BorderRadius.circular(16),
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
                                          ).withOpacity(0.4),
                                          blurRadius: 20,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                      : null,
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: Text(
                                    player.name,
                                    style: TextStyle(
                                      color:
                                          isSelected
                                              ? Colors.white
                                              : const Color(0xFFc5c6d0),
                                      fontSize: 18,
                                      fontWeight:
                                          isSelected
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                if (isSelected)
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Result message
                  if (guessed && resultMessage != null)
                    Container(
                      padding: const EdgeInsets.all(20),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        gradient:
                            isCorrect
                                ? const LinearGradient(
                                  colors: [
                                    Color(0xFF00d2ff),
                                    Color(0xFF3a7bd5),
                                  ],
                                )
                                : const LinearGradient(
                                  colors: [
                                    Color(0xFFe94560),
                                    Color(0xFFff6b9d),
                                  ],
                                ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: (isCorrect
                                    ? const Color(0xFF00d2ff)
                                    : const Color(0xFFe94560))
                                .withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isCorrect
                                ? Icons.celebration_rounded
                                : Icons.close_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              resultMessage!,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Guess button
                  if (!guessed)
                    _buildButton(
                      text: 'SUBMIT GUESS',
                      icon: Icons.how_to_vote_rounded,
                      onPressed: selectedPlayer != null ? _submitGuess : null,
                      enabled: selectedPlayer != null,
                    ),

                  // View Results button
                  if (guessed)
                    _buildButton(
                      text: 'VIEW RESULTS',
                      icon: Icons.emoji_events_rounded,
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/result',
                          arguments: {'players': players, 'word': word},
                        );
                      },
                      enabled: true,
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required IconData icon,
    required VoidCallback? onPressed,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient:
                enabled
                    ? const LinearGradient(
                      colors: [Color(0xFFe94560), Color(0xFFff6b9d)],
                    )
                    : null,
            color: enabled ? null : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            boxShadow:
                enabled
                    ? [
                      BoxShadow(
                        color: const Color(0xFFe94560).withOpacity(0.5),
                        blurRadius: 25,
                        spreadRadius: 3,
                      ),
                    ]
                    : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: enabled ? Colors.white : Colors.white.withOpacity(0.5),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                icon,
                color: enabled ? Colors.white : Colors.white.withOpacity(0.5),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
