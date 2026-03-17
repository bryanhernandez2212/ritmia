import 'package:flutter/material.dart';
import 'dart:math' as math;

class FloatingNotesBackground extends StatefulWidget {
  const FloatingNotesBackground({super.key});

  @override
  State<FloatingNotesBackground> createState() => _FloatingNotesBackgroundState();
}

class _FloatingNotesBackgroundState extends State<FloatingNotesBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: List.generate(15, (index) {
            final random = math.Random(index);
            final startX = random.nextDouble() * MediaQuery.of(context).size.width;
            final startY = random.nextDouble() * MediaQuery.of(context).size.height;
            final speed = random.nextDouble() * 0.5 + 0.5;
            
            // Calculate current position based on animation
            double currentY = startY - (_controller.value * 200 * speed);
            if (currentY < -50) currentY = MediaQuery.of(context).size.height + 50;

            final isLeft = startX < MediaQuery.of(context).size.width / 2;
            final colorOptions = [
              const Color(0xFF7209B7).withOpacity(0.3), // Vibrant Purple
              const Color(0xFF2D5BFF).withOpacity(0.3), // Electric Blue
              const Color(0xFF00E5FF).withOpacity(0.3), // Cyan
            ];

            return Positioned(
              left: startX + math.sin(_controller.value * 2 * math.pi + index) * 20,
              top: currentY,
              child: Transform.rotate(
                angle: _controller.value * 2 * math.pi * (isLeft ? 1 : -1) + index,
                child: Icon(
                  index % 3 == 0 ? Icons.music_note : Icons.music_video_rounded,
                  color: colorOptions[index % colorOptions.length],
                  size: random.nextDouble() * 30 + 20,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
