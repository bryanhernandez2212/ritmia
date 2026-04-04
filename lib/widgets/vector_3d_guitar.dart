import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class Vector3DGuitar extends StatefulWidget {
  final double rotationY;
  final double rotationX;
  final double scale;
  final String? highlightedPart;

  const Vector3DGuitar({
    super.key,
    this.rotationY = 0,
    this.rotationX = 0,
    this.scale = 1.0,
    this.highlightedPart,
  });

  @override
  State<Vector3DGuitar> createState() => _Vector3DGuitarState();
}

class _Vector3DGuitarState extends State<Vector3DGuitar> {
  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      scale: widget.scale,
      child: CustomPaint(
        painter: Guitar3DPainter(
          rotationY: widget.rotationY,
          rotationX: widget.rotationX,
          highlightedPart: widget.highlightedPart,
        ),
        size: const Size(280, 500),
      ),
    );
  }
}

class Guitar3DPainter extends CustomPainter {
  final double rotationY;
  final double rotationX;
  final String? highlightedPart;

  Guitar3DPainter({
    required this.rotationY,
    required this.rotationX,
    this.highlightedPart,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Depth factor for 3D parallax
    final double depth = 15.0;
    final double offsetX = math.sin(rotationY) * depth;
    final double offsetY = math.sin(rotationX) * depth;

    // --- DRAWING LAYERS (Back to Front) ---

    // 1. Body Side/Thickness (Simulates 3D depth)
    _drawBodyThickness(canvas, center, size, offsetX, offsetY);

    // 2. Front Face (The Body)
    _drawGuitarBody(canvas, center.translate(offsetX, offsetY), size);

    // 3. Soundhole (Agujero) with Inner Shadow
    _drawSoundhole(canvas, center.translate(offsetX * 1.2, offsetY * 1.2 + size.height * 0.08), size);

    // 4. Bridge (Puente)
    _drawBridge(canvas, center.translate(offsetX * 1.1, offsetY * 1.1 + size.height * 0.28), size);

    // 5. Mástil (Neck)
    _drawNeck(canvas, center.translate(offsetX * 1.4, offsetY * 1.4 - size.height * 0.15), size);

    // 6. Cabeza (Headstock)
    _drawHeadstock(canvas, center.translate(offsetX * 1.8, offsetY * 1.8 - size.height * 0.45), size);

    // 7. Cuerdas (Strings) with metallic sheen
    _drawStrings(canvas, center, size, offsetX, offsetY);
    
    // 8. Part Highlighting (Glow effect)
    if (highlightedPart != null) {
      _drawPartHighlight(canvas, center, size, offsetX, offsetY);
    }
    
    // 9. Global Highlights (Light Source simulation)
    _drawGlobalLighting(canvas, size, offsetX, offsetY);
  }

  void _drawPartHighlight(Canvas canvas, Offset center, Size size, double offsetX, double offsetY) {
     final paint = Paint()
      ..color = AppColors.brightOrange.withOpacity(0.3)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      
     Offset target = center.translate(offsetX, offsetY);
     
     if (highlightedPart == 'Cabeza') {
       target = center.translate(offsetX * 1.8, offsetY * 1.8 - size.height * 0.45);
       canvas.drawCircle(target, 40, paint);
     } else if (highlightedPart == 'Mástil') {
       target = center.translate(offsetX * 1.4, offsetY * 1.4 - size.height * 0.15);
       canvas.drawRect(Rect.fromCenter(center: target, width: 60, height: 150), paint);
     } else if (highlightedPart == 'Cuerpo') {
       canvas.drawCircle(target, 120, paint);
     } else if (highlightedPart == 'Boca') {
       target = center.translate(offsetX * 1.2, offsetY * 1.2 + size.height * 0.08);
       canvas.drawCircle(target, 50, paint);
     } else if (highlightedPart == 'Cuerdas') {
       target = center.translate(offsetX * 1.3, offsetY * 1.3 - size.height * 0.1);
       canvas.drawRect(Rect.fromCenter(center: target, width: 40, height: 250), paint);
     }
  }

  void _drawBodyThickness(Canvas canvas, Offset center, Size size, double offsetX, double offsetY) {
    final paint = Paint()
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.fill;
      
    // Simplified thickness: draw a darker version slightly offset behind
    _drawBodyPath(canvas, center.translate(-2, 2), size, paint);
  }

  void _drawGuitarBody(Canvas canvas, Offset center, Size size) {
    final path = _getBodyPath(center, size);
    
    // Pro-Digital Wood Gradient
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.1, -0.2),
        colors: [
          const Color(0xFFAB47BC).withOpacity(0.2), // Subtle purple tint for premium feel
          const Color(0xFF8D6E63), // Main Mahogany
          const Color(0xFF4E342E), // Darker edge
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(path.getBounds());

    canvas.drawPath(path, paint);

    // Edge highlight (Rim Light)
    final rimPaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(path, rimPaint);
  }

  void _drawSoundhole(Canvas canvas, Offset center, Size size) {
    final double radius = size.width * 0.13;
    
    // Deep hole shadow
    canvas.drawCircle(center, radius, Paint()..color = Colors.black);
    
    // Rosette (Decorative rings)
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    for (int i = 0; i < 3; i++) {
       ringPaint.color = [AppColors.brightOrange, Colors.white24, AppColors.brightOrange][i].withOpacity(0.3);
       canvas.drawCircle(center, radius + 4 + (i * 3), ringPaint);
    }
    
    // Inner shadow simulation
    final innerShadowPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.black, Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, innerShadowPaint);
  }

  void _drawBridge(Canvas canvas, Offset center, Size size) {
    final paint = Paint()..color = const Color(0xFF212121);
    final double width = size.width * 0.35;
    final double height = 18.0;

    final rect = Rect.fromCenter(center: center, width: width, height: height);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)), paint);
    
    // Saddle (Hueso del puente)
    final saddlePaint = Paint()..color = Colors.white70;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center.translate(0, -2), width: width * 0.8, height: 4), 
        const Radius.circular(2)
      ), 
      saddlePaint
    );
  }

  void _drawNeck(Canvas canvas, Offset center, Size size) {
    final paint = Paint()..color = const Color(0xFF1B1B1B);
    final double neckWidth = size.width * 0.16;
    final double neckHeight = size.height * 0.55;

    final rect = Rect.fromCenter(
      center: center, 
      width: neckWidth, 
      height: neckHeight
    );
    
    canvas.drawRect(rect, paint);
    
    // Frets (Metallic Trastes)
    final fretPaint = Paint()
      ..color = const Color(0xFFB0B0B0).withOpacity(0.5)
      ..strokeWidth = 2.0;
    
    for (int i = 0; i < 18; i++) {
      double y = rect.top + (rect.height / 18) * i;
      // Perspective: frets get closer together at the top (visually)
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), fretPaint);
    }
  }

  void _drawHeadstock(Canvas canvas, Offset center, Size size) {
    final paint = Paint()..color = const Color(0xFF3E2723);
    final double headWidth = size.width * 0.22;
    final double headHeight = size.height * 0.15;

    final path = Path()
      ..moveTo(center.dx - headWidth * 0.4, center.dy + headHeight * 0.5)
      ..lineTo(center.dx + headWidth * 0.4, center.dy + headHeight * 0.5)
      ..lineTo(center.dx + headWidth * 0.5, center.dy - headHeight * 0.4)
      ..quadraticBezierTo(center.dx, center.dy - headHeight * 0.6, center.dx - headWidth * 0.5, center.dy - headHeight * 0.4)
      ..close();
    
    canvas.drawPath(path, paint);
    
    // Premium Tuning Pegs (Chrome)
    final pegPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE0E0E0), Color(0xFF757575)],
      ).createShader(Rect.fromLTWH(center.dx - 50, center.dy - 30, 100, 60));
      
    for (int i = 0; i < 3; i++) {
        canvas.drawCircle(center.translate(-headWidth * 0.55, -headHeight * 0.2 + i * 20), 5, pegPaint);
        canvas.drawCircle(center.translate(headWidth * 0.55, -headHeight * 0.2 + i * 20), 5, pegPaint);
    }
  }

  void _drawStrings(Canvas canvas, Offset center, Size size, double offsetX, double offsetY) {
    final double neckWidth = size.width * 0.16;
    final double startY = center.dy - size.height * 0.5;
    final double endY = center.dy + size.height * 0.28;
    
    for (int i = 0; i < 6; i++) {
      final paint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withOpacity(0.2),
            Colors.white,
            Colors.white.withOpacity(0.2),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTWH(0, startY, 1, endY - startY))
        ..strokeWidth = 0.8 + (i * 0.2); // Strings get slightly thicker
      
      double x = center.dx - neckWidth * 0.4 + (neckWidth * 0.8 / 5) * i;
      // Apply perspective offset to strings separately
      double sOffset = (offsetX * 1.5) + (i - 2.5) * 1.5;
      canvas.drawLine(Offset(x + sOffset, startY + offsetY * 1.5), Offset(x + offsetX * 1.1, endY + offsetY * 1.1), paint);
    }
  }

  void _drawGlobalLighting(Canvas canvas, Size size, double offsetX, double offsetY) {
    // Top-left soft highlight
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white.withOpacity(0.1), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  Path _getBodyPath(Offset center, Size size) {
    final path = Path();
    final double w = size.width * 0.7;
    final double h = size.height * 0.5;
    
    // Top Bout
    path.addOval(Rect.fromCenter(
      center: center.translate(0, -h * 0.2), 
      width: w * 0.8, 
      height: h * 0.65
    ));
    
    // Bottom Bout
    path.addOval(Rect.fromCenter(
      center: center.translate(0, h * 0.25), 
      width: w, 
      height: h * 0.85
    ));
    
    return path;
  }
  
  void _drawBodyPath(Canvas canvas, Offset center, Size size, Paint paint) {
     canvas.drawPath(_getBodyPath(center, size), paint);
  }

  @override
  bool shouldRepaint(covariant Guitar3DPainter oldDelegate) {
    return oldDelegate.rotationY != rotationY || 
           oldDelegate.rotationX != rotationX || 
           oldDelegate.highlightedPart != highlightedPart;
  }
}
