import 'dart:math';
import '../models/player.dart';
import '../data/word_categories.dart';

class GameEngine {
  static List<Player> createPlayers({
    required List<String> names,
    required int imposters,
    required String category,
  }) {
    final random = Random();
    final words = WordCategories.getWords(category);
    final chosenWord = words[random.nextInt(words.length)];

    final roles = List<String>.filled(names.length, chosenWord);

    for (int i = 0; i < imposters; i++) {
      roles[i] = 'IMPOSTER';
    }

    roles.shuffle();

    return List.generate(
      names.length,
      (i) => Player(name: names[i], role: roles[i]),
    );
  }
}
