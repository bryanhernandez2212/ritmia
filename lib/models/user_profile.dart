import '../theme/app_colors.dart';

class UserProfile {
  final String username;
  final String displayName;
  final int level;
  final int experience;
  final int streak;
  final List<String> badges;
  final List<String> instruments;
  final String? avatarUrl;
  final bool isCurrentUser;
  final int? age;
  final String? skillLevel;
  final DateTime? lastActiveDate;
  final List<int> completedLevels;

  UserProfile({
    required this.username,
    required this.displayName,
    required this.level,
    required this.experience,
    required this.streak,
    required this.badges,
    required this.instruments,
    this.avatarUrl,
    this.isCurrentUser = false,
    this.age,
    this.skillLevel,
    this.lastActiveDate,
    required this.completedLevels,
  });

  factory UserProfile.mock(String username, String level) {
    return UserProfile(
      username: username,
      displayName: username,
      level: 1,
      experience: 0,
      streak: 0,
      badges: [],
      instruments: [],
      completedLevels: [],
    );
  }
}
