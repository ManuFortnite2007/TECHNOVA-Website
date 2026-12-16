import 'package:flutter/material.dart';

class GymCoreLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const GymCoreLogo({
    super.key,
    this.size = 46,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * .28),
      ),
      child: Icon(
        Icons.fitness_center_rounded,
        size: size * .52,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );

    if (!showText) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 12),
        Text(
          'GYMCORE',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
        ),
      ],
    );
  }
}
