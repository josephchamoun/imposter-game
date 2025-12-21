import 'package:flutter/material.dart';
import '../../models/player.dart';

class ResultScreen extends StatefulWidget {
  final List<Player> players;
  final Map<Player, Set<Player>> votes;
  final String word;

  const ResultScreen({
    super.key,
    required this.players,
    required this.votes,
    required this.word,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late Map<Player, int> voteCount;
  late List<Player> eliminatedPlayers;
  late bool regularsWin;

  @override
  void initState() {
    super.initState();

    // Animation setup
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

    // Count votes
    voteCount = {};
    for (var player in widget.players) {
      voteCount[player] = 0;
    }
    widget.votes.forEach((voter, votedPlayers) {
      for (var p in votedPlayers) {
        voteCount[p] = (voteCount[p] ?? 0) + 1;
      }
    });

    // Determine eliminated players (most votes)
    int maxVotes =
        voteCount.values.isEmpty
            ? 0
            : voteCount.values.reduce((a, b) => a > b ? a : b);
    eliminatedPlayers =
        voteCount.entries
            .where((entry) => entry.value == maxVotes)
            .map((entry) => entry.key)
            .toList();

    // Determine winner
    // If any imposters remain in the game → imposters win
    bool impostersEliminated = eliminatedPlayers.every((p) => p.isImposter);
    regularsWin = impostersEliminated;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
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
                  // Winner header
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors:
                            regularsWin
                                ? [Color(0xFF00d2ff), Color(0xFF3a7bd5)]
                                : [Color(0xFFe94560), Color(0xFFff6b9d)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (regularsWin
                                  ? Color(0xFF00d2ff)
                                  : Color(0xFFe94560))
                              .withOpacity(0.5),
                          blurRadius: 25,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          regularsWin
                              ? Icons.emoji_events_rounded
                              : Icons.dangerous_rounded,
                          size: 60,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          regularsWin
                              ? 'Regular Players Win!'
                              : 'Imposters Win!',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (widget.word.isNotEmpty) ...[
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
                              'Word: "${widget.word}"',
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

                  // Votes section
                  Expanded(
                    child: ListView(
                      children:
                          widget.players.map((player) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient:
                                    player.isImposter
                                        ? LinearGradient(
                                          colors: [
                                            const Color(
                                              0xFF8B0000,
                                            ).withOpacity(0.3),
                                            const Color(
                                              0xFFe94560,
                                            ).withOpacity(0.2),
                                          ],
                                        )
                                        : LinearGradient(
                                          colors: [
                                            const Color(
                                              0xFF00d2ff,
                                            ).withOpacity(0.2),
                                            const Color(
                                              0xFF3a7bd5,
                                            ).withOpacity(0.1),
                                          ],
                                        ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color:
                                      player.isImposter
                                          ? const Color(
                                            0xFFe94560,
                                          ).withOpacity(0.5)
                                          : const Color(
                                            0xFF00d2ff,
                                          ).withOpacity(0.5),
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor:
                                        player.isImposter
                                            ? Colors.redAccent
                                            : Colors.blueAccent,
                                    child: Icon(
                                      player.isImposter
                                          ? Icons.dangerous_rounded
                                          : Icons.person,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          player.name,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Votes: ${voteCount[player] ?? 0}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.white70,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (eliminatedPlayers.contains(player))
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.orangeAccent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'ELIMINATED',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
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

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
