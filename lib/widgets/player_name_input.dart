import 'package:flutter/material.dart';

class PlayerNameInput extends StatelessWidget {
  final int index;
  final TextEditingController controller;

  const PlayerNameInput({
    super.key,
    required this.index,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: 'Player ${index + 1} name',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
