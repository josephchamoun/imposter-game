// ...existing code...
import 'package:flutter/material.dart';
import 'package:one_of_us/features/home/home-screen.dart';
import 'package:one_of_us/features/reveal/reveal-screen.dart';
import 'package:one_of_us/features/setup/setup-screen.dart';
import 'package:one_of_us/features/discussion/discussion_screen.dart';
import 'package:one_of_us/features/guess/guess_screen.dart';
import 'package:one_of_us/features/result/result_screen.dart';
import 'package:one_of_us/models/player.dart';
// ...existing code...

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const HomeScreen(),
  '/setup': (context) => const SetupScreen(),
  '/reveal': (context) => const RevealScreen(),
  '/discussion': (context) => const DiscussionScreen(),
  '/guess': (context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final players =
        (args != null && args['players'] is List)
            ? List<Player>.from(args['players'] as List<dynamic>)
            : <Player>[];
    final word =
        (args != null && args['word'] is String) ? args['word'] as String : '';
    return GuessScreen(playersArg: players, wordArg: word);
  },
  '/result': (context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final players =
        (args != null && args['players'] is List)
            ? List<Player>.from(args['players'] as List<dynamic>)
            : <Player>[];

    final word =
        (args != null && args['word'] is String) ? args['word'] as String : '';

    final votes =
        (args != null && args['votes'] is Map<Player, Set<Player>>)
            ? args['votes'] as Map<Player, Set<Player>>
            : <Player, Set<Player>>{};

    return ResultScreen(players: players, word: word, votes: votes);
  },
};
// ...existing code...
