import 'package:flutter/material.dart';
import 'package:imposter_game/features/home/home-screen.dart';
import 'package:imposter_game/features/reveal/reveal-screen.dart';
import 'package:imposter_game/features/setup/setup-screen.dart';
import 'package:imposter_game/features/discussion/discussion_screen.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const HomeScreen(),
  '/setup': (context) => const SetupScreen(),
  '/reveal': (context) => const RevealScreen(),
  '/discussion': (context) => const DiscussionScreen(),
};
