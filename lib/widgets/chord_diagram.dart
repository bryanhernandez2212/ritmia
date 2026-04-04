import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ChordDiagram extends StatelessWidget {
  final Map<int, int?> positions; // String index (1-6) to Fret number (0-5, null for X)
  final Map<int, int>? fingers;    // String index to Finger number (1-4)
  final int? barreFret;           // If a barre is present
  final int? barreFrom;           // Starting string for barre
  final int? barreTo;             // Ending string for barre

  const ChordDiagram({
    super.key,
    required this.positions,
    this.fingers,
    this.barreFret,
    this.barreFrom,
    this.barreTo,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(200, 240),
      painter: ChordPainter(
        positions: positions,
        fingers: fingers,
        barreFret: barreFret,
        barreFrom: barreFrom,
        barreTo: barreTo,
      ),
    );
  }
}

class ChordPainter extends CustomPainter {
  final Map<int, int?> positions;
  final Map<int, int>? fingers;
  final int? barreFret;
  final int? barreFrom;
  final int? barreTo;

  ChordPainter({
    required this.positions,
    this.fingers,
    this.barreFret,
    this.barreFrom,
    this.barreTo,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 2;

    final double fretWidth = size.width;
    final double fretHeight = size.height;
    final int numStrings = 6;
    final int numFrets = 5;

    final double stringSpacing = fretWidth / (numStrings - 1);
    final double fretSpacing = fretHeight / numFrets;

    // Draw frets
    for (int i = 0; i <= numFrets; i++) {
      canvas.drawLine(
        Offset(0, i * fretSpacing),
        Offset(fretWidth, i * fretSpacing),
        paint..color = i == 0 ? Colors.white : Colors.white.withOpacity(0.2),
      );
    }

    // Draw strings
    for (int i = 0; i < numStrings; i++) {
      canvas.drawLine(
        Offset(i * stringSpacing, 0),
        Offset(i * stringSpacing, fretHeight),
        paint..color = Colors.white.withOpacity(0.2),
      );
    }

    // Draw markers for X or O strings
    final markerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 1; i <= 6; i++) {
      final pos = positions[i];
      if (pos == null) {
        // Draw X above string
        _drawX(canvas, Offset((6 - i) * stringSpacing, -15), 6, Colors.redAccent);
      } else if (pos == 0) {
        // Draw O above string
        canvas.drawCircle(
          Offset((6 - i) * stringSpacing, -15),
          4,
          markerPaint..color = AppColors.cyanBright,
        );
      }
    }

    // Draw Barre if exists
    if (barreFret != null && barreFrom != null && barreTo != null) {
      final double y = (barreFret! - 0.5) * fretSpacing;
      final double xFrom = (6 - barreFrom!) * stringSpacing;
      final double xTo = (6 - barreTo!) * stringSpacing;
      
      final barrePaint = Paint()
        ..color = AppColors.vibrantPurple.withOpacity(0.8)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 24;
      
      canvas.drawLine(Offset(xFrom, y), Offset(xTo, y), barrePaint);
    }

    // Draw finger positions
    final dotPaint = Paint()..color = AppColors.cyanBright;
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    positions.forEach((stringIndex, fret) {
      if (fret != null && fret > 0) {
        final double x = (6 - stringIndex) * stringSpacing;
        final double y = (fret - 0.5) * fretSpacing;
        
        // Don't draw dots if they are covered by barre and same fret
        if (barreFret == fret && stringIndex >= barreTo! && stringIndex <= barreFrom!) {
          // covered by barre
        } else {
          canvas.drawCircle(Offset(x, y), 12, dotPaint);
        }

        // Draw finger number if provided
        if (fingers != null && fingers![stringIndex] != null) {
          textPainter.text = TextSpan(
            text: fingers![stringIndex].toString(),
            style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
          );
          textPainter.layout();
          textPainter.paint(canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
        }
      }
    });

    // Draw Nut (thicker first line)
    canvas.drawLine(
      const Offset(0, 0),
      Offset(fretWidth, 0),
      paint..strokeWidth = 4..color = Colors.white,
    );
  }

  void _drawX(Canvas canvas, Offset center, double size, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    canvas.drawLine(center + Offset(-size/2, -size/2), center + Offset(size/2, size/2), paint);
    canvas.drawLine(center + Offset(size/2, -size/2), center + Offset(-size/2, size/2), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
