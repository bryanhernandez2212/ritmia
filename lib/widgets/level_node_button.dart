import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class LevelNodeButton extends StatefulWidget {
  final int level;
  final String title;
  final IconData icon;
  final Color color;
  final bool isLocked;
  final bool isCurrent;
  final bool showBap;
  final VoidCallback? onTap;

  const LevelNodeButton({
    super.key,
    required this.level,
    required this.title,
    required this.icon,
    required this.color,
    this.isLocked = false,
    this.isCurrent = false,
    this.showBap = false,
    this.onTap,
  });

  @override
  State<LevelNodeButton> createState() => _LevelNodeButtonState();
}

class _LevelNodeButtonState extends State<LevelNodeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      reverseDuration: const Duration(milliseconds: 200),
    );

    // Jelly bounce effect
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.85).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 50.0),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.05).chain(CurveTween(curve: Curves.elasticOut)), weight: 50.0),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 50.0),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.isLocked) return;
    setState(() => _isPressed = true);
    _controller.animateTo(0.5, duration: const Duration(milliseconds: 100)); // Press down to 0.85 scale
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.isLocked) return;
    setState(() => _isPressed = false);
    _controller.forward(from: 0.5).then((_) {
      _controller.value = 0.0;
      if (widget.onTap != null) widget.onTap!();
    });
  }

  void _handleTapCancel() {
    if (widget.isLocked) return;
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final double buttonSize = 75.0;
    final double depth = _isPressed ? 2.0 : 8.0;
    
    final Color mainColor = widget.isLocked ? AppColors.surfaceDark : widget.color;
    final Color shadowColor = widget.isLocked 
        ? Colors.black.withOpacity(0.5) 
        : _darken(widget.color, 0.3);
    final Color borderColor = widget.isLocked 
        ? Colors.grey[700]! 
        : _lighten(widget.color, 0.2);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            );
          },
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Current level aura glow
                if (widget.isCurrent)
                  Container(
                    width: buttonSize + 30,
                    height: buttonSize + 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.color.withOpacity(0.2),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 10,
                        )
                      ],
                    ),
                  ),
                  
                // 3D Button implementation
                Container(
                  width: buttonSize,
                  height: buttonSize + 8.0, // Extra height for the maximum 3D shadow depth
                  child: Stack(
                    children: [
                      // Bottom shadow (3D effect)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: buttonSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: shadowColor,
                          ),
                        ),
                      ),
                      
                      // Top interactive part
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 100),
                        curve: Curves.easeOutCubic,
                        top: 8.0 - depth,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: buttonSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: mainColor,
                            border: Border.all(
                              color: borderColor,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            widget.isLocked ? Icons.lock_rounded : widget.icon,
                            color: widget.isLocked ? Colors.grey[600] : Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Mascot Bap representation
                if (widget.showBap)
                  Positioned(
                    top: -35,
                    right: -25,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceDark,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.brightOrange, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brightOrange.withOpacity(0.4),
                            blurRadius: 12,
                          )
                        ],
                      ),
                      child: const Text('🐒', style: TextStyle(fontSize: 26)),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (widget.title.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: 120, // Constrain width so text wraps cleanly if long
            child: Text(
              widget.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                color: widget.isLocked ? AppColors.textSecondary : Colors.white,
                fontWeight: widget.isLocked ? FontWeight.normal : FontWeight.w600,
                fontSize: 13,
                height: 1.2,
                shadows: widget.isLocked ? null : [
                  Shadow(
                    color: Colors.black.withOpacity(0.8),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  )
                ]
              ),
            ),
          ),
        ],
      ],
    );
  }



  Color _darken(Color color, [double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }
  
  Color _lighten(Color color, [double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }
}
