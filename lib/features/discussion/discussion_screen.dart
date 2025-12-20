import 'package:flutter/material.dart';
import '../../models/player.dart';

class DiscussionScreen extends StatefulWidget {
  const DiscussionScreen({super.key});

  @override
  State<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends State<DiscussionScreen>
    with TickerProviderStateMixin {
  late List<Player> players;
  late List<String> turns;
  int currentTurn = 0;
  bool get isLastTurn => currentTurn == turns.length - 1;

  late AnimationController _animationController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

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

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _animationController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    players = List<Player>.from(args['players']);
    turns = _generateTurns(players);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _nextTurn() {
    if (currentTurn < turns.length - 1) {
      setState(() {
        currentTurn++;
        _animationController.reset();
        _animationController.forward();
      });
    }
  }

  void _goToGuess() {
    String roundWord = '';
    try {
      roundWord =
          players.firstWhere((p) => !p.isImposter && p.role.isNotEmpty).role;
    } catch (_) {
      roundWord = '';
    }

    Navigator.pushNamed(
      context,
      '/guess',
      arguments: {'players': players, 'word': roundWord},
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = turns[currentTurn];
    final isRandomTurn = text.contains('Random ask');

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
          'Discussion Round',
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
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Progress indicator
                _buildProgressIndicator(),

                const SizedBox(height: 40),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Main card with the turn information
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: ScaleTransition(
                              scale: _scaleAnimation,
                              child: Container(
                                width: double.infinity,
                                constraints: const BoxConstraints(
                                  maxWidth: 500,
                                ),
                                padding: const EdgeInsets.all(40),
                                decoration: BoxDecoration(
                                  gradient:
                                      isRandomTurn
                                          ? const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFFe94560),
                                              Color(0xFFff6b9d),
                                            ],
                                          )
                                          : LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Colors.white.withOpacity(0.1),
                                              Colors.white.withOpacity(0.05),
                                            ],
                                          ),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color:
                                        isRandomTurn
                                            ? const Color(0xFFff6b9d)
                                            : Colors.white.withOpacity(0.2),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          isRandomTurn
                                              ? const Color(
                                                0xFFe94560,
                                              ).withOpacity(0.5)
                                              : Colors.black.withOpacity(0.3),
                                      blurRadius: 30,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    // Icon
                                    Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color:
                                            isRandomTurn
                                                ? Colors.white.withOpacity(0.2)
                                                : Colors.white.withOpacity(0.1),
                                        border: Border.all(
                                          color:
                                              isRandomTurn
                                                  ? Colors.white.withOpacity(
                                                    0.4,
                                                  )
                                                  : Colors.white.withOpacity(
                                                    0.2,
                                                  ),
                                          width: 2,
                                        ),
                                      ),
                                      child: Icon(
                                        isRandomTurn
                                            ? Icons.shuffle_rounded
                                            : Icons.forum_rounded,
                                        size: 40,
                                        color: Colors.white,
                                      ),
                                    ),

                                    const SizedBox(height: 32),

                                    // Turn text
                                    Text(
                                      text,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.5,
                                        height: 1.3,
                                      ),
                                    ),

                                    if (isRandomTurn) ...[
                                      const SizedBox(height: 16),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.3),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Text(
                                          'Anyone can ask anyone!',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 40),

                          // Info box
                          if (!isLastTurn)
                            FadeTransition(
                              opacity: _fadeAnimation,
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.1),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      color: const Color(
                                        0xFFc5c6d0,
                                      ).withOpacity(0.7),
                                      size: 24,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Take your time to discuss. You can skip to guess anytime.',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: const Color(
                                            0xFFc5c6d0,
                                          ).withOpacity(0.7),
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Action buttons
                if (!isLastTurn) ...[
                  // Next turn button
                  _buildButton(
                    text: 'NEXT TURN',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _nextTurn,
                    isPrimary: false,
                  ),
                  const SizedBox(height: 12),
                  // Skip to guess button
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: _buildButton(
                      text: 'SKIP TO GUESS',
                      icon: Icons.how_to_vote_rounded,
                      onPressed: _goToGuess,
                      isPrimary: true,
                    ),
                  ),
                ] else
                  // Final guess button
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: _buildButton(
                      text: 'TIME TO GUESS!',
                      icon: Icons.how_to_vote_rounded,
                      onPressed: _goToGuess,
                      isPrimary: true,
                    ),
                  ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Turn ${currentTurn + 1} of ${turns.length}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFFc5c6d0),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Stack(
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            FractionallySizedBox(
              widthFactor: (currentTurn + 1) / turns.length,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFe94560), Color(0xFFff6b9d)],
                  ),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFe94560).withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isPrimary,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient:
              isPrimary
                  ? const LinearGradient(
                    colors: [Color(0xFFe94560), Color(0xFFff6b9d)],
                  )
                  : null,
          color: isPrimary ? null : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border:
              isPrimary
                  ? null
                  : Border.all(color: Colors.white.withOpacity(0.2), width: 2),
          boxShadow:
              isPrimary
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
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(width: 12),
            Icon(icon, color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }

  List<String> _generateTurns(List<Player> players) {
    final shuffled = List<Player>.from(players)..shuffle();

    List<String> result = [];

    for (int i = 0; i < shuffled.length - 1; i++) {
      result.add('${shuffled[i].name} ask ${shuffled[i + 1].name}');
    }

    result.add('Random ask 🤔');

    return result;
  }
}
