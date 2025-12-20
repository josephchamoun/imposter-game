import 'package:flutter/material.dart';
import '../../models/player.dart';

class ResultScreen extends StatefulWidget {
  final List<Player> players;
  final String word;

  const ResultScreen({super.key, required this.players, required this.word});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routeArgs =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final displayWord =
        widget.word.isNotEmpty
            ? widget.word
            : (routeArgs != null && routeArgs['word'] is String
                ? routeArgs['word'] as String
                : '');

    final imposters = widget.players.where((p) => p.isImposter).toList();
    final regulars = widget.players.where((p) => !p.isImposter).toList();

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
          'Round Results',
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
                  // Trophy header
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFe94560), Color(0xFFff6b9d)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFe94560).withOpacity(0.5),
                          blurRadius: 25,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          size: 60,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Game Over!',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                        if (displayWord.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Word: "$displayWord"',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Results list
                  Expanded(
                    child: ListView(
                      children: [
                        // Imposters section
                        _buildSectionHeader(
                          'Imposters',
                          Icons.dangerous_rounded,
                          true,
                        ),
                        const SizedBox(height: 12),
                        ...imposters.map(
                          (player) =>
                              _buildPlayerCard(player, displayWord, true),
                        ),

                        const SizedBox(height: 24),

                        // Regular players section
                        _buildSectionHeader(
                          'Regular Players',
                          Icons.check_circle_rounded,
                          false,
                        ),
                        const SizedBox(height: 12),
                        ...regulars.map(
                          (player) =>
                              _buildPlayerCard(player, displayWord, false),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // New round button
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(
                        context,
                        '/setup',
                        arguments: {
                          'players': widget.players.map((p) => p.name).toList(),
                        },
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFe94560), Color(0xFFff6b9d)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFe94560).withOpacity(0.5),
                            blurRadius: 25,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'START NEW ROUND',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(
                            Icons.replay_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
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

  Widget _buildSectionHeader(String title, IconData icon, bool isImposter) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            gradient:
                isImposter
                    ? const LinearGradient(
                      colors: [Color(0xFF8B0000), Color(0xFFe94560)],
                    )
                    : const LinearGradient(
                      colors: [Color(0xFF00d2ff), Color(0xFF3a7bd5)],
                    ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerCard(Player player, String displayWord, bool isImposter) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient:
            isImposter
                ? LinearGradient(
                  colors: [
                    const Color(0xFF8B0000).withOpacity(0.3),
                    const Color(0xFFe94560).withOpacity(0.2),
                  ],
                )
                : LinearGradient(
                  colors: [
                    const Color(0xFF00d2ff).withOpacity(0.2),
                    const Color(0xFF3a7bd5).withOpacity(0.1),
                  ],
                ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isImposter
                  ? const Color(0xFFe94560).withOpacity(0.5)
                  : const Color(0xFF00d2ff).withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient:
                  isImposter
                      ? const LinearGradient(
                        colors: [Color(0xFF8B0000), Color(0xFFe94560)],
                      )
                      : const LinearGradient(
                        colors: [Color(0xFF00d2ff), Color(0xFF3a7bd5)],
                      ),
            ),
            child: Icon(
              isImposter ? Icons.dangerous_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isImposter ? 'IMPOSTER 😈' : 'Word: "$displayWord"',
                  style: TextStyle(
                    fontSize: 15,
                    color:
                        isImposter
                            ? const Color(0xFFff6b9d)
                            : const Color(0xFF00d2ff),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
