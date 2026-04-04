import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/app_colors.dart';
import '../../models/user_profile.dart';
import '../../services/firebase_service.dart';

class ProfileScreen extends StatelessWidget {
  final UserProfile? profile;

  const ProfileScreen({super.key, this.profile});

  @override
  Widget build(BuildContext context) {
    if (profile != null) {
      return _buildProfileView(context, profile!);
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: Center(child: Text('No has iniciado sesión', style: TextStyle(color: Colors.white))),
      );
    }

    return FutureBuilder<UserProfile?>(
      future: FirebaseService().getUserProfile(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.backgroundDark,
            body: Center(child: CircularProgressIndicator(color: AppColors.cyanBright)),
          );
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return const Scaffold(
            backgroundColor: AppColors.backgroundDark,
            body: Center(child: Text('Error al cargar datos del perfil', style: TextStyle(color: Colors.white))),
          );
        }

        final p = snapshot.data!;
        final displayProfile = UserProfile(
          username: p.username,
          displayName: p.displayName,
          level: p.level,
          experience: p.experience,
          streak: p.streak,
          badges: p.badges,
          instruments: p.instruments,
          avatarUrl: p.avatarUrl,
          isCurrentUser: true,
          age: p.age,
          skillLevel: p.skillLevel,
          lastActiveDate: p.lastActiveDate,
          completedLevels: p.completedLevels,
        );

        return _buildProfileView(context, displayProfile);
      },
    );
  }

  Widget _buildProfileView(BuildContext context, UserProfile displayProfile) {
    return Scaffold(
      backgroundColor: displayProfile.isCurrentUser
          ? Colors.transparent
          : AppColors.backgroundDark,
      appBar: displayProfile.isCurrentUser
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'Perfil de Músico',
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 18),
              ),
            ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24.0),
        child: Column(
          children: [
            _buildHeader(displayProfile),
            _buildLevelProgress(displayProfile),
            _buildStats(displayProfile),
            const SizedBox(height: 30),
            _buildSectionTitle('Instrumentos'),
            _buildInstrumentProgress(displayProfile),
            if (displayProfile.isCurrentUser) ...[
              const SizedBox(height: 30),
              _buildSectionTitle('Configuración'),
              _buildSettingsMenu(context),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(UserProfile profile) {
    final userEmail =
        FirebaseAuth.instance.currentUser?.email ?? 'correo@ejemplo.com';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cyanBright, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cyanBright.withOpacity(0.3),
                  blurRadius: 15,
                ),
              ],
            ),
            child: CircleAvatar(
              backgroundColor: AppColors.surfaceDark,
              child: (profile.avatarUrl == null || profile.avatarUrl == '')
                  ? const Icon(Icons.person, size: 40, color: Colors.white)
                  : Image.network(profile.avatarUrl ?? ''),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.displayName.isNotEmpty 
                      ? profile.displayName 
                      : (profile.username.isNotEmpty ? profile.username : 'Músico'),
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  userEmail,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.brightOrange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.brightOrange.withOpacity(0.5)),
                  ),
                  child: Text(
                    'NIVEL ${profile.level}',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brightOrange,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (profile.isCurrentUser)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.white),
              onPressed: () {},
            ),
        ],
      ),
    );
  }

  Widget _buildStats(UserProfile profile) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _buildStatCard(
            profile.streak.toString(),
            'Racha días',
            Icons.local_fire_department,
            AppColors.brightOrange,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            profile.experience.toString(),
            'Total XP',
            Icons.star,
            AppColors.vibrantPurple,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            profile.badges.length.toString(),
            'Insignias',
            Icons.emoji_events,
            AppColors.cyanBright,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String val, String label, IconData icon, Color color) {
    bool isStreak = label.toLowerCase().contains('racha');
    int streakVal = int.tryParse(val) ?? 0;
    bool hasActiveStreak = isStreak && streakVal > 0;

    return Container(
      width: 110,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasActiveStreak ? AppColors.brightOrange : color.withOpacity(0.3),
          width: hasActiveStreak ? 2 : 1,
        ),
        boxShadow: hasActiveStreak ? [
          BoxShadow(
            color: AppColors.brightOrange.withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ] : null,
      ),
      child: Column(
        children: [
          Icon(
            icon, 
            color: hasActiveStreak ? AppColors.brightOrange : color, 
            size: hasActiveStreak ? 28 : 24,
          ),
          const SizedBox(height: 8),
          Text(
            val,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstrumentProgress(UserProfile profile) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: profile.instruments.map((inst) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      inst,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (profile.skillLevel != null)
                      Text(
                        profile.skillLevel!,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.cyanBright,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: profile.level.toDouble(),
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.cyanBright,
                    ),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSettingsMenu(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            _buildSettingsItem(
              Icons.color_lens_outlined,
              'Tema y Apariencia',
              'Oscuro',
            ),
            const Divider(color: Colors.white10, height: 1),
            ListTile(
              onTap: () {
                Navigator.of(context).pushReplacementNamed('/auth');
              },
              leading: const Icon(Icons.logout, color: AppColors.errorRed),
              title: Text(
                'Cerrar Sesión',
                style: GoogleFonts.inter(
                  color: AppColors.errorRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(IconData icon, String title, String? trailingText) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(
        title,
        style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ],
      ),
      onTap: () {},
    );
  }

  Widget _buildLevelProgress(UserProfile profile) {
    double progress = (profile.experience % 100) / 100.0;
    int xpToNext = 100 - (profile.experience % 100);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progreso de nivel',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                '$xpToNext XP para el nivel ${profile.level + 1}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.surfaceDark,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.brightOrange),
            ),
          ),
        ],
      ),
    );
  }
}
