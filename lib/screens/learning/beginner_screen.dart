import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../widgets/floating_notes.dart';
import '../../widgets/bap_mascot.dart';
import '../../services/firebase_service.dart';
import '../../models/user_profile.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../community/community_screen.dart';
import '../community/profile_screen.dart';
import '../tools/metronome_screen.dart';

class BeginnerScreen extends StatefulWidget {
  const BeginnerScreen({super.key});

  @override
  State<BeginnerScreen> createState() => _BeginnerScreenState();
}

class _BeginnerScreenState extends State<BeginnerScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const _LearnContent(),
    const CommunityScreen(),
    const MetronomeScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Shared Background for all screens to maintain consistency
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF1E1E2C), // Dark purple/blue
                  AppColors.backgroundDark,
                  const Color(0xFF121218), // Deep dark floor
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
          const FloatingNotesBackground(),

          Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: IndexedStack(index: _currentIndex, children: _screens),
                ),
              ),
              _buildBottomNav(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(0, 16, 0, bottomPadding > 0 ? bottomPadding : 16),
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
          _buildNavItem(Icons.home, 'Aprender', 0),
          _buildNavItem(Icons.forum, 'Comunidad', 1),
          _buildNavItem(Icons.timer, 'Metrónomo', 2),
          _buildNavItem(Icons.person, 'Perfil', 3),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isActive = _currentIndex == index;
    Color color = isActive ? AppColors.cyanBright : AppColors.textSecondary;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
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
      ),
    );
  }
}

class _LearnContent extends StatefulWidget {
  const _LearnContent();

  @override
  State<_LearnContent> createState() => _LearnContentState();
}

class _LearnContentState extends State<_LearnContent> {
  UserProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // 1. Actualizar racha primero
      await FirebaseService().updateStreak(user.uid);
      
      // 2. Cargar perfil actualizado
      final profile = await FirebaseService().getUserProfile(user.uid);
      if (mounted) {
        setState(() {
          _profile = profile;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.cyanBright),
      );
    }

    return Stack(
      children: [
        // Custom Garage Grid/Wall effect only for Learn
        Opacity(
          opacity: 0.15,
          child: CustomPaint(painter: GarageGridPainter(), size: Size.infinite),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            Expanded(child: _buildPath(context)),
          ],
        ),
        Positioned(
          bottom: 20,
          right: 20,
          child: BapMascot(
            message: _profile != null && _profile!.streak > 0 
                ? '¡Llevas una racha de ${_profile!.streak} días! ¡No te detengas!'
                : '¡Empieza tu racha hoy practicando un poco!',
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Daily Quests Icon with notification dot
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/missions'),
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceDark,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.vibrantPurple.withOpacity(0.5),
                        ),
                      ),
                      child: const Icon(
                        Icons.assignment_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.errorRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.brightOrange.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: AppColors.brightOrange,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_profile?.streak ?? 0}',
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
              border: Border.all(
                color: AppColors.vibrantPurple.withOpacity(0.8),
                width: 1,
              ),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20.0,
                          vertical: 20.0,
                        ),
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
                    Container(width: 2, color: Colors.black.withOpacity(0.15)),
                    Container(
                      width: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.assignment_outlined,
                        color: Colors.white,
                        size: 36,
                      ),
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

  Widget _buildPath(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 40.0),
      child: Center(
        child: SizedBox(
          height: 280, // Increased height for path and animations
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // The connected horizontal path line
              Positioned.fill(
                child: CustomPaint(
                  painter: HorizontalPathPainter(
                    completedCount: (_profile?.completedLevels ?? []).length,
                  ),
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Level 1
                  Transform.translate(
                    offset: const Offset(0, 40),
                    child: LevelNodeButton(
                      level: 1,
                      title: 'Prueba de Principiante',
                      icon: Icons.assignment_outlined,
                      color: AppColors.vibrantPurple,
                      isLocked: false,
                      isCompleted: (_profile?.completedLevels ?? []).contains(1),
                      isCurrent: !(_profile?.completedLevels ?? []).contains(1),
                      onTap: () {
                        if ((_profile?.completedLevels ?? []).contains(1)) {
                          _showCompletedDialog(context, 'Prueba de Principiante');
                        } else {
                          Navigator.pushNamed(context, '/quiz').then((_) => _loadProfile());
                        }
                      },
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
                      isCompleted: (_profile?.completedLevels ?? []).contains(2),
                      isCurrent: (_profile?.completedLevels ?? []).contains(1) && 
                                !(_profile?.completedLevels ?? []).contains(2),
                      onTap: () {
                        if ((_profile?.completedLevels ?? []).contains(2)) {
                          _showCompletedDialog(context, 'Conoce tu instrumento');
                        } else {
                          Navigator.pushNamed(context, '/instrument-learning').then((_) => _loadProfile());
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 60),

                  // Level 3
                  Transform.translate(
                    offset: const Offset(0, 20),
                    child: LevelNodeButton(
                      level: 3,
                      title: 'Acordes Básicos',
                      icon: Icons.music_note,
                      color: AppColors.vibrantPurple,
                      isLocked: false,
                      isCompleted: (_profile?.completedLevels ?? []).contains(3),
                      onTap: () {
                        if ((_profile?.completedLevels ?? []).contains(3)) {
                          _showCompletedDialog(context, 'Acordes Básicos');
                        } else {
                          Navigator.pushNamed(context, '/chord-learning');
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 60),

                  // Level 4 (Mi Primer Ritmo)
                  Transform.translate(
                    offset: const Offset(0, -40),
                    child: LevelNodeButton(
                      level: 4,
                      title: 'Mi Primer Ritmo',
                      icon: Icons.waves,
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

  void _showCompletedDialog(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 16),
            Text(
              '¡TAREA COMPLETADA!',
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ya dominaste "$title". ¡Sigue así!',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text('ENTENDIDO', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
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
  final int completedCount;
  HorizontalPathPainter({this.completedCount = 0});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width == 0 || size.height == 0) return;

    final paint = Paint()
      ..color = AppColors.surfaceDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12.0
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = AppColors.brightOrange.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final path = Path();

    // Base Path (Grey)
    double startY = size.height / 2 + 40;
    path.moveTo(-20, startY);
    path.lineTo(37.5, size.height / 2 + 40); // Node 1
    path.cubicTo(90, size.height / 2 + 40, 100, size.height / 2 - 30, 172.5, size.height / 2 - 30); // Node 2
    path.cubicTo(220, size.height / 2 - 30, 240, size.height / 2 + 20, 307.5, size.height / 2 + 20); // Node 3
    path.cubicTo(360, size.height / 2 + 20, 380, size.height / 2 - 40, 442.5, size.height / 2 - 40); // Node 4
    path.lineTo(size.width + 20, size.height / 2 - 40);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);

    // Active/Completed Progress Path (Orange highlight)
    if (completedCount > 0) {
      final activePaint = Paint()
        ..color = AppColors.brightOrange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round;

      final activePath = Path();
      activePath.moveTo(-20, startY);
      
      if (completedCount >= 1) {
        activePath.lineTo(37.5, size.height / 2 + 40);
      }
      if (completedCount >= 2) {
        activePath.cubicTo(90, size.height / 2 + 40, 100, size.height / 2 - 30, 172.5, size.height / 2 - 30);
      }
      if (completedCount >= 3) {
        activePath.cubicTo(220, size.height / 2 - 30, 240, size.height / 2 + 20, 307.5, size.height / 2 + 20);
      }
      if (completedCount >= 4) {
        activePath.cubicTo(360, size.height / 2 + 20, 380, size.height / 2 - 40, 442.5, size.height / 2 - 40);
        activePath.lineTo(size.width + 20, size.height / 2 - 40);
      }
      
      canvas.drawPath(activePath, activePaint);
    }
  }

  @override
  bool shouldRepaint(covariant HorizontalPathPainter oldDelegate) => 
      oldDelegate.completedCount != completedCount;
}

class LevelNodeButton extends StatelessWidget {
  final int level;
  final String title;
  final IconData icon;
  final Color color;
  final bool isLocked;
  final bool isCurrent;
  final bool isCompleted;
  final VoidCallback onTap;

  const LevelNodeButton({
    super.key,
    required this.level,
    required this.title,
    required this.icon,
    required this.color,
    this.isLocked = false,
    this.isCurrent = false,
    this.isCompleted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // If completed or locked, we use grey scales
    // Completed: Dark/Opaque Grey for "Off" look
    final nodeColor = isLocked 
        ? Colors.white.withOpacity(0.05) 
        : (isCompleted ? const Color(0xFF2A2A2A) : color);
    
    return GestureDetector(
      onTap: isLocked ? null : onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              if (isCurrent)
                // Pulsing glow for current level - slightly smaller to avoid overflow
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.9, end: 1.1),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeInOut,
                  builder: (context, scale, child) {
                    return Container(
                      width: 80 * scale,
                      height: 80 * scale,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.35),
                            blurRadius: 20 * scale,
                            spreadRadius: 5 * scale,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: nodeColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCurrent ? Colors.white : Colors.white.withOpacity(0.2),
                    width: isCurrent ? 3 : 2,
                  ),
                  boxShadow: [
                    if (!isLocked && !isCompleted)
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: Icon(
                  isLocked ? Icons.lock_outline : icon,
                  color: isLocked ? Colors.white.withOpacity(0.3) : (isCompleted ? Colors.white.withOpacity(0.5) : Colors.white),
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 100,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                color: isLocked ? Colors.white.withOpacity(0.3) : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
