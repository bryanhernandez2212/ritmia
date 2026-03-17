import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../widgets/floating_notes.dart';
import '../widgets/level_node_button.dart';

class BeginnerScreen extends StatelessWidget {
  const BeginnerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1E1E2C), // Dark purple/blue
                  AppColors.backgroundDark,
                  Color(0xFF121218), // Deep dark floor
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
          // Custom Garage Grid/Wall effect
          Opacity(
            opacity: 0.15,
            child: CustomPaint(
              painter: GarageGridPainter(),
              size: Size.infinite,
            ),
          ),
          const FloatingNotesBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                Expanded(
                  child: _buildPath(),
                ),
                _buildBottomNav(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.brightOrange.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_fire_department, color: AppColors.brightOrange, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      '0',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brightOrange,
                      ),
                    ),
                  ],
                ),
               ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.vibrantPurple,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.vibrantPurple.withOpacity(0.8), width: 1),
              boxShadow: [
                BoxShadow(
                  color: _darken(AppColors.vibrantPurple, 0.2),
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  offset: const Offset(0, 10),
                  blurRadius: 4,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NIVEL 1, TAREA 1',
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white.withOpacity(0.8),
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Prueba de Principiante',
                              style: GoogleFonts.outfit(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: 2,
                      color: Colors.black.withOpacity(0.15),
                    ),
                    Container(
                      width: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.assignment_outlined, color: Colors.white, size: 36),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _darken(Color color, [double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  Widget _buildPath() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 40.0),
      child: Center(
        child: SizedBox(
          height: 200, // Fixed height to allow up/down offset for nodes
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // The connected horizontal path line
              Positioned.fill(
                child: CustomPaint(
                  painter: HorizontalPathPainter(),
                ),
              ),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Level 1 (Current)
                  Transform.translate(
                    offset: const Offset(0, 40),
                    child: LevelNodeButton(
                      level: 1,
                      title: 'Prueba de Principiante',
                      icon: Icons.assignment_outlined,
                      color: AppColors.vibrantPurple,
                      isLocked: false,
                      isCurrent: true,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 60),

                  // Level 2
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: LevelNodeButton(
                      level: 2,
                      title: 'Conoce tu instrumento',
                      icon: Icons.search,
                      color: AppColors.electricBlue,
                      isLocked: false,
                      isCurrent: false,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 60),

                  // Level 3
                  Transform.translate(
                    offset: const Offset(0, 20),
                    child: LevelNodeButton(
                      level: 3,
                      title: 'Tu primer ritmo',
                      icon: Icons.waves,
                      color: AppColors.textSecondary,
                      isLocked: true,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 60),

                  // Level 4
                  Transform.translate(
                    offset: const Offset(0, -40),
                    child: LevelNodeButton(
                      level: 4,
                      title: 'Acordes Básicos',
                      icon: Icons.music_note,
                      color: AppColors.textSecondary,
                      isLocked: true,
                      onTap: () {},
                    ),
                  ),
                  
                  // Extra spacing at the end
                  const SizedBox(width: 80),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(Icons.home, 'Aprender', AppColors.cyanBright, true),
          _buildNavItem(Icons.forum, 'Comunidad', AppColors.textSecondary, false),
          _buildNavItem(Icons.storefront, 'Tienda', AppColors.textSecondary, false),
          _buildNavItem(Icons.person, 'Perfil', AppColors.textSecondary, false),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, Color color, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            color: color,
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

class GarageGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.vibrantPurple.withOpacity(0.3)
      ..strokeWidth = 1.0;

    final double gridSpace = 40.0;
    
    // Draw horizontal lines with perspective (closer together at top, further at bottom)
    for (double i = 0; i < size.height; i += gridSpace) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
    
    // Draw vertical lines
    for (double i = 0; i < size.width; i += gridSpace) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HorizontalPathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.width == 0 || size.height == 0) return;

    final paint = Paint()
      ..color = AppColors.surfaceDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12.0
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = AppColors.vibrantPurple.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final path = Path();
    
    // Starting point
    double startY = size.height / 2 + 40;
    path.moveTo(-20, startY);

    // Node 1 (0, 40)
    path.lineTo(37.5, size.height / 2 + 40); 
    
    // Curve to Node 2 (135, -30)
    path.cubicTo(
      90, size.height / 2 + 40, 
      100, size.height / 2 - 30, 
      172.5, size.height / 2 - 30
    );
    
    // Curve to Node 3 (270, 20)
    path.cubicTo(
      220, size.height / 2 - 30, 
      240, size.height / 2 + 20, 
      307.5, size.height / 2 + 20
    );
    
    // Curve to Node 4 (405, -40)
    path.cubicTo(
      360, size.height / 2 + 20, 
      380, size.height / 2 - 40, 
      442.5, size.height / 2 - 40
    );
    
    // End line extending out
    path.lineTo(size.width + 20, size.height / 2 - 40);

    // Draw the dark background path with a glowing aura
    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
    
    // Draw an inner glowing active path up to Node 2 (since we are on Level 1)
    final activePaint = Paint()
      ..color = AppColors.vibrantPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;
      
    final activePath = Path();
    activePath.moveTo(-20, startY);
    activePath.lineTo(37.5, size.height / 2 + 40);
    activePath.cubicTo(
      90, size.height / 2 + 40, 
      100, size.height / 2 - 30, 
      172.5, size.height / 2 - 30
    );
    canvas.drawPath(activePath, activePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
