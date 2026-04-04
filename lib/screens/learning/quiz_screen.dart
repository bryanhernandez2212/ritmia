import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;
import '../../theme/app_colors.dart';
import '../../services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isAnswered = false;
  int? _selectedOptionIndex;
  bool _showResult = false;
  bool _isSavingXP = false;
  int _newLevel = 1;
  bool _levelUp = false;

  late AnimationController _shakeController;
  late ConfettiController _confettiController;
  AudioPlayer? _audioPlayer;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': '¿Qué elemento de la música marca el pulso o el tiempo?',
      'options': ['Melodía', 'Ritmo', 'Letra'],
      'correctIndex': 1,
    },
    {
      'question': '¿Qué es una melodía?',
      'options': [
        'Un conjunto de sonidos ordenados que forman una idea musical',
        'El volumen de una canción',
        'El instrumento que se usa',
      ],
      'correctIndex': 0,
    },
    {
      'question': '¿Qué es un acorde?',
      'options': [
        'Una sola nota',
        'Varias notas que suenan al mismo tiempo',
        'El silencio en la música',
      ],
      'correctIndex': 1,
    },
  ];

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );

    // Safely initialize AudioPlayer
    try {
      _audioPlayer = AudioPlayer();
    } catch (e) {
      debugPrint('AudioPlayer initialization failed: $e');
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _confettiController.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  void _handleAnswer(int index) {
    if (_isAnswered) return;

    final bool isCorrect =
        index == _questions[_currentQuestionIndex]['correctIndex'];

    setState(() {
      _selectedOptionIndex = index;
      _isAnswered = true;
      if (isCorrect) {
        _score++;
        _playSFX('correct.mp3');
      } else {
        _playSFX('incorrect.mp3');
        _shakeController.forward(from: 0.0);
      }
    });

    _showFeedbackPanel(isCorrect);
  }

  void _playSFX(String fileName) async {
    // Built-in fallback that doesn't need native plugin linking
    SystemSound.play(SystemSoundType.click);

    // Note: The user needs to add these files to assets/audio/
    // AND must stop and run the app again for the plugin to link.
    try {
      if (_audioPlayer != null) {
        await _audioPlayer!.play(AssetSource('audio/$fileName'));
      }
    } catch (e) {
      debugPrint('AudioPlayer play failed (likely plugin not linked): $e');
    }
  }

  void _nextQuestion() {
    Navigator.of(context).pop(); // Close feedback panel
    setState(() {
      if (_currentQuestionIndex < _questions.length - 1) {
        _currentQuestionIndex++;
        _isAnswered = false;
        _selectedOptionIndex = null;
      } else {
        _showResult = true;
        _saveQuizResults();
        if (_score > 0) {
          _confettiController.play();
          _playSFX('victory.mp3');
        }
      }
    });
  }

  Future<void> _saveQuizResults() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _score == 0) return;

    setState(() => _isSavingXP = true);

    try {
      final totalXP = _score * 10;
      await FirebaseService().completeLevel(user.uid, 1);
      final result = await FirebaseService().addExperience(user.uid, totalXP);
      
      if (mounted) {
        setState(() {
          _levelUp = result['levelUp'] ?? false;
          _newLevel = result['newLevel'] ?? 1;
          _isSavingXP = false;
        });

        if (_levelUp) {
          _showLevelUpDialog();
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isSavingXP = false);
      debugPrint('Error saving XP: $e');
    }
  }

  void _showLevelUpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.stars, color: AppColors.brightOrange, size: 60),
            const SizedBox(height: 16),
            Text(
              '¡NUEVO NIVEL!',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ahora eres Nivel $_newLevel',
              style: GoogleFonts.inter(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brightOrange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text('¡GENIAL!', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeedbackPanel(bool isCorrect) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildFeedbackOverlay(isCorrect),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          SafeArea(
            child: _showResult ? _buildResultScreen() : _buildQuizContent(),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.cyanBright,
                AppColors.vibrantPurple,
                AppColors.brightOrange,
                Colors.white,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizContent() {
    final question = _questions[_currentQuestionIndex];
    double progress = (_currentQuestionIndex + 1) / _questions.length;

    return Column(
      children: [
        _buildHeader(progress),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                _buildMascotMessage(question['question'] as String),
                const SizedBox(height: 40),
                ...List.generate(
                  (question['options'] as List).length,
                  (index) => _buildOptionCard(
                    index,
                    (question['options'] as List)[index] as String,
                  ),
                ),
              ],
            ),
          ),
        ),
        _buildBottomCheckButton(),
      ],
    );
  }

  Widget _buildHeader(double progress) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white70),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withOpacity(0.1),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.cyanBright,
                ),
                minHeight: 12,
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Icon(Icons.favorite, color: AppColors.errorRed),
          const SizedBox(width: 4),
          const Text(
            '5',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildMascotMessage(String question) {
    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.vibrantPurple, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.vibrantPurple.withOpacity(0.2),
                blurRadius: 10,
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.face,
              size: 50,
              color: AppColors.cyanBright,
            ), // Placeholder for Bap
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Text(
              question,
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionCard(int index, String text) {
    bool isSelected = _selectedOptionIndex == index;
    bool isCorrect = index == _questions[_currentQuestionIndex]['correctIndex'];

    Color borderColor = Colors.white.withOpacity(0.1);
    Color bgColor = AppColors.surfaceDark;

    if (_isAnswered) {
      if (isSelected) {
        borderColor = isCorrect ? AppColors.successGreen : AppColors.errorRed;
        bgColor = isCorrect
            ? AppColors.successGreen.withOpacity(0.1)
            : AppColors.errorRed.withOpacity(0.1);
      } else if (isCorrect) {
        borderColor = AppColors.successGreen;
      }
    } else if (isSelected) {
      borderColor = AppColors.electricBlue;
    }

    Widget card = Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: isSelected
            ? [BoxShadow(color: borderColor.withOpacity(0.3), blurRadius: 10)]
            : [],
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: borderColor),
            ),
            child: Center(
              child: Text(
                String.fromCharCode(65 + index),
                style: TextStyle(
                  color: borderColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(fontSize: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );

    // Shake animation if selected and incorrect
    if (isSelected && _isAnswered && !isCorrect) {
      return AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          final double offset =
              math.sin(_shakeController.value * math.pi * 4.0) * 8.0;
          return Transform.translate(offset: Offset(offset, 0), child: child);
        },
        child: card,
      );
    }

    return GestureDetector(onTap: () => _handleAnswer(index), child: card);
  }

  Widget _buildBottomCheckButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: ElevatedButton(
        onPressed: _selectedOptionIndex != null && !_isAnswered
            ? () => _handleAnswer(_selectedOptionIndex!)
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _selectedOptionIndex != null
              ? AppColors.vibrantPurple
              : Colors.white12,
          minimumSize: const Size(double.infinity, 60),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          'COMPROBAR',
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackOverlay(bool isCorrect) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isCorrect ? const Color(0xFF1B3B2B) : const Color(0xFF3B1B1B),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border.all(
          color: isCorrect ? AppColors.successGreen : AppColors.errorRed,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.error,
                color: isCorrect ? AppColors.successGreen : AppColors.errorRed,
                size: 40,
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCorrect ? '¡Excelente!' : '¡Oops!',
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isCorrect
                          ? AppColors.successGreen
                          : AppColors.errorRed,
                    ),
                  ),
                  Text(
                    isCorrect ? 'Vas por buen camino' : 'Sigue practicando',
                    style: GoogleFonts.inter(color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _nextQuestion,
            style: ElevatedButton.styleFrom(
              backgroundColor: isCorrect
                  ? AppColors.successGreen
                  : AppColors.errorRed,
              minimumSize: const Size(double.infinity, 60),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              'CONTINUAR',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    double percentage = _score / _questions.length;
    String title = percentage == 1.0
        ? '¡Increíble!'
        : percentage > 0.5
        ? '¡Bien hecho!'
        : 'Sigue practicando';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_isSavingXP)
          const Center(
            child: CircularProgressIndicator(color: AppColors.cyanBright),
          )
        else ...[
          const Icon(
            Icons.emoji_events,
            size: 100,
            color: AppColors.warningYellow,
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Completaste tu primera tarea de Ritmia',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildResultStat('XP GANADO', '+${_score * 10}', Icons.bolt, Colors.orange),
              _buildResultStat(
                'PRECISIÓN',
                '${(percentage * 100).toInt()}%',
                Icons.track_changes,
                Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48.0),
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cyanBright,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 8,
                shadowColor: AppColors.cyanBright.withOpacity(0.5),
              ),
              child: Text(
                'FINALIZAR',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResultStat(
    String label,
    String val,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 30),
        ),
        const SizedBox(height: 12),
        Text(
          val,
          style: GoogleFonts.outfit(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
