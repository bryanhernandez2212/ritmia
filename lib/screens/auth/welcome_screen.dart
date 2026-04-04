import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../widgets/floating_notes.dart';
import '../../widgets/formal_text_field.dart';
import '../../services/firebase_service.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final TextEditingController _ageController = TextEditingController();
  String _selectedLevel = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final ageText = _ageController.text.trim();
    
    if (ageText.isEmpty) {
      _showError('Por favor ingresa tu edad');
      return;
    }
    if (_selectedLevel.isEmpty) {
      _showError('Por favor selecciona tu nivel de experiencia');
      return;
    }

    final int? age = int.tryParse(ageText);
    if (age == null || age < 5 || age > 100) {
      _showError('Por favor ingresa una edad válida');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await _firebaseService.getCurrentUser();
      if (user != null) {
        // Just save age and level
        await _firebaseService.updateUserProfileSetup(user.uid, age, _selectedLevel);
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/beginner');
    } catch (e) {
      _showError('Error al guardar. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: AppColors.errorRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          const FloatingNotesBackground(),
          SafeArea(
            child: SingleChildScrollView(
               padding: const EdgeInsets.symmetric(
                horizontal: 32.0,
                vertical: 40.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 48),
                  Text(
                    'Bienvenido a Ritmia',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Personalicemos tu experiencia para empezar.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 56),

                  // Age Input
                  Text(
                    '¿Cuántos años tienes?',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FormalTextField(
                    hintText: 'Tu edad',
                    prefixIcon: Icons.cake_outlined,
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 48),

                  // Level Selection
                  Text(
                    'Nivel de experiencia',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildLevelCard(
                    'Principiante',
                    'Empiezo desde cero',
                    Icons.star_border,
                    AppColors.cyanBright,
                  ),
                  const SizedBox(height: 12),
                  _buildLevelCard(
                    'Intermedio',
                    'Conozco lo básico',
                    Icons.star_half,
                    AppColors.vibrantPurple,
                  ),
                  const SizedBox(height: 12),
                  _buildLevelCard(
                    'Avanzado',
                    'Toco con fluidez',
                    Icons.star,
                    AppColors.brightOrange,
                  ),

                  const SizedBox(height: 56),

                  // Start Button
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.electricBlue.withOpacity(0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.electricBlue,
                        disabledBackgroundColor: Colors.white.withValues(alpha: 0.1),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading 
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              'CONTINUAR',
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    bool isSelected = _selectedLevel == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLevel = title;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.08) : AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? color.withOpacity(0.8)
                : Colors.white.withOpacity(0.05),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: isSelected
                          ? color.withOpacity(0.8)
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: color, size: 24),
          ],
        ),
      ),
    );
  }
}
