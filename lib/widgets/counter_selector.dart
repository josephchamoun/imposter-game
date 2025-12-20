import 'package:flutter/material.dart';

class CounterSelector extends StatelessWidget {
  final String title;
  final int value;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  const CounterSelector({
    super.key,
    required this.title,
    required this.value,
    this.onIncrement,
    this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18)),
        Row(
          children: [
            IconButton(onPressed: onDecrement, icon: const Icon(Icons.remove)),
            Text(value.toString(), style: const TextStyle(fontSize: 20)),
            IconButton(onPressed: onIncrement, icon: const Icon(Icons.add)),
          ],
        ),
      ],
    );
  }
}
