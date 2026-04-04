import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../widgets/daily_quest_card.dart';
import '../../widgets/bap_mascot.dart';

class MissionsScreen extends StatelessWidget {
  const MissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1E1E2C),
                  AppColors.backgroundDark,
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Custom App Bar
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceDark,
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Tus Misiones',
                        style: GoogleFonts.outfit(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 100),
                    children: [
                      _buildSectionTitle('Misiones Diarias'),
                      const DailyQuestCard(
                        title: 'Ritmo Constante',
                        subtitle: 'Practica el acorde de Do',
                        icon: Icons.music_note,
                        progress: 0.6,
                        reward: '50 XP',
                        color: AppColors.vibrantPurple,
                      ),
                      const DailyQuestCard(
                        title: 'Oído Musical',
                        subtitle: 'Completa 2 lecciones de teoría',
                        icon: Icons.headphones,
                        progress: 0.2,
                        reward: '30 XP',
                        color: AppColors.cyanBright,
                      ),
                      
                      const SizedBox(height: 24),
                      _buildSectionTitle('Misiones Semanales'),
                      const DailyQuestCard(
                        title: 'Maestro del Tempo',
                        subtitle: 'Usa el metrónomo por 15 min',
                        icon: Icons.timer,
                        progress: 0.8,
                        reward: '200 XP',
                        color: AppColors.brightOrange,
                      ),
                      const DailyQuestCard(
                        title: 'Comunidad Viva',
                        subtitle: 'Comenta en 3 posts',
                        icon: Icons.forum,
                        progress: 1.0,
                        reward: '100 XP',
                        color: AppColors.electricBlue,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Bap Mascot as a guide
          const Positioned(
            bottom: 30,
            right: 20,
            child: BapMascot(
              message: '¡Completa tus misiones para obtener más XP y recompensas!',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
