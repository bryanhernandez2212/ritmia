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
            final screenWidth = MediaQuery.of(context).size.width;
            final screenHeight = MediaQuery.of(context).size.height;
            
            final startX = random.nextDouble() * screenWidth;
            final startY = random.nextDouble() * screenHeight;
            final speed = random.nextDouble() * 0.5 + 0.5;
            
            // Seamless looping: Offset the initial startY by the animation value
            // and wrap around using modulo of the total travel distance.
            const padding = 100.0;
            final totalHeight = screenHeight + padding;
            double currentY = (startY - (_controller.value * totalHeight * speed)) % totalHeight;
            currentY -= 50; // Offset back to include padding area (-50 to height + 50)

            final isLeft = startX < screenWidth / 2;
            final colorOptions = [
              const Color(0xFF7209B7).withOpacity(0.35), // Vibrant Purple
              const Color(0xFF2D5BFF).withOpacity(0.35), // Electric Blue
              const Color(0xFF00E5FF).withOpacity(0.35), // Cyan
            ];

            return Positioned(
              left: startX + math.sin(_controller.value * 2 * math.pi + index) * 20,
              top: currentY,
              child: Transform.rotate(
                angle: _controller.value * 2 * math.pi * (isLeft ? 1 : -1) + index,
                child: Icon(
                  index % 3 == 0 ? Icons.music_note : Icons.music_video_rounded,
                  color: colorOptions[index % colorOptions.length],
                  size: random.nextDouble() * 35 + 20,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
