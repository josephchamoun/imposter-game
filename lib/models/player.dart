class Player {
  final String name;
  final String role; // either word OR 'IMPOSTER'

  Player({required this.name, required this.role});

  bool get isImposter => role == 'IMPOSTER';
}
