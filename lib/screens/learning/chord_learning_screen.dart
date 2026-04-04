import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import '../../theme/app_colors.dart';
import '../../widgets/chord_diagram.dart';
import '../../widgets/floating_notes.dart';

class ChordLearningScreen extends StatefulWidget {
  const ChordLearningScreen({super.key});

  @override
  State<ChordLearningScreen> createState() => _ChordLearningScreenState();
}

class ChordData {
  final String name;
  final String englishName;
  final Map<int, int> positions;
  final Map<int, int> fingers;
  final int? barreFret;
  final int? barreFrom;
  final int? barreTo;
  final List<String> instructions;
  final String audioAsset;

  const ChordData({
    required this.name,
    required this.englishName,
    required this.positions,
    required this.fingers,
    this.barreFret,
    this.barreFrom,
    this.barreTo,
    required this.instructions,
    required this.audioAsset,
  });
}

enum ChordStep { positioning, listening, practicing, success }

class _ChordLearningScreenState extends State<ChordLearningScreen>
    with TickerProviderStateMixin {
  late AudioPlayer _audioPlayer;
  late ConfettiController _confettiController;
  ChordStep _currentStep = ChordStep.positioning;
  int _currentChordIndex = 0; // Starting at DO (C)
  int _unlockedChordIndex = 0; // Progress tracking
  late AnimationController _micPulseController;
  late AnimationController _entryController;
  late ScrollController _scrollController;
  bool _isVerifying = false;
  bool _isLessonCompleted = false;

  static const List<ChordData> basicChords = [
    ChordData(
      name: 'DO',
      englishName: 'C Major',
      positions: {2: 1, 4: 2, 5: 3},
      fingers: {2: 1, 4: 2, 5: 3},
      instructions: [
        'Dedo 1 (Índice): Cuerda 2, traste 1.',
        'Dedo 2 (Medio): Cuerda 4, traste 2.',
        'Dedo 3 (Anular): Cuerda 5, traste 3.',
        'Cuerdas 1, 3 y 6 suenan al aire.',
      ],
      audioAsset: 'audio/chord_c.mp3',
    ),
    ChordData(
      name: 'RE',
      englishName: 'D Major',
      positions: {1: 2, 2: 3, 3: 2},
      fingers: {1: 2, 2: 3, 3: 1},
      instructions: [
        'Dedo 1 (Índice): Cuerda 3, traste 2.',
        'Dedo 2 (Medio): Cuerda 1, traste 2.',
        'Dedo 3 (Anular): Cuerda 2, traste 3.',
        'Cuerda 4 suena al aire. Evita tocar la 5 y 6.',
      ],
      audioAsset: 'audio/chord_d.mp3',
    ),
    ChordData(
      name: 'MI',
      englishName: 'E Major',
      positions: {3: 1, 4: 2, 5: 2},
      fingers: {3: 1, 4: 3, 5: 2},
      instructions: [
        'Dedo 1 (Índice): Cuerda 3, traste 1.',
        'Dedo 2 (Medio): Cuerda 5, traste 2.',
        'Dedo 3 (Anular): Cuerda 4, traste 2.',
        'Todas las demás cuerdas suenan al aire.',
      ],
      audioAsset: 'audio/chord_e.mp3',
    ),
    ChordData(
      name: 'FA',
      englishName: 'F Major',
      positions: {6: 1, 5: 3, 4: 3, 3: 2, 2: 1, 1: 1},
      fingers: {6: 1, 5: 3, 4: 4, 3: 2, 2: 1, 1: 1},
      barreFret: 1,
      barreFrom: 6,
      barreTo: 1,
      instructions: [
        'Dedo 1 (Índice): Cejilla en el traste 1.',
        'Dedo 2 (Medio): Cuerda 3, traste 2.',
        'Dedo 3 (Anular): Cuerda 5, traste 3.',
        'Dedo 4 (Meñique): Cuerda 4, traste 3.',
      ],
      audioAsset: 'audio/chord_f.mp3',
    ),
    ChordData(
      name: 'SOL',
      englishName: 'G Major',
      positions: {1: 3, 5: 2, 6: 3},
      fingers: {1: 4, 5: 2, 6: 3},
      instructions: [
        'Dedo 1 (Índice): Cuerda 5, traste 2.',
        'Dedo 2 (Medio): Cuerda 6, traste 3.',
        'Dedo 3 (Anular): Cuerda 1, traste 3.',
        'Cuerdas 2, 3 y 4 suenan al aire.',
      ],
      audioAsset: 'audio/chord_g.mp3',
    ),
    ChordData(
      name: 'LA',
      englishName: 'A Major',
      positions: {2: 2, 3: 2, 4: 2},
      fingers: {2: 3, 3: 2, 4: 1},
      instructions: [
        'Dedo 1 (Índice): Cuerda 4, traste 2.',
        'Dedo 2 (Medio): Cuerda 3, traste 2.',
        'Dedo 3 (Anular): Cuerda 2, traste 2.',
        'Cuerdas 1 y 5 al aire. Evita la 6.',
      ],
      audioAsset: 'audio/chord_a.mp3',
    ),
    ChordData(
      name: 'SI',
      englishName: 'B Major',
      positions: {5: 2, 4: 4, 3: 4, 2: 4, 1: 2},
      fingers: {5: 1, 4: 2, 3: 3, 2: 4, 1: 1},
      barreFret: 2,
      barreFrom: 5,
      barreTo: 1,
      instructions: [
        'Dedo 1 (Índice): Cejilla en el traste 2.',
        'Dedo 2 (Medio): Cuerda 4, traste 4.',
        'Dedo 3 (Anular): Cuerda 3, traste 4.',
        'Dedo 4 (Meñique): Cuerda 2, traste 4.',
      ],
      audioAsset: 'audio/chord_b.mp3',
    ),
  ];

  ChordData get _currentChord => basicChords[_currentChordIndex];

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _scrollController = ScrollController();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _micPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _entryController.forward();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _scrollController.dispose();
    _confettiController.dispose();
    _micPulseController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  void _nextChord() {
    if (_currentChordIndex < basicChords.length - 1 &&
        _currentChordIndex < _unlockedChordIndex) {
      setState(() {
        _currentStep = ChordStep.positioning;
        _isVerifying = false;
        _currentChordIndex++;
        _entryController.reset();
        _entryController.forward();
      });
      _scrollToTop();
    }
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    }
  }

  void _playSound() async {
    if (_currentStep == ChordStep.positioning) {
      setState(() {
        _currentStep = ChordStep.listening;
      });

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _currentStep == ChordStep.listening) {
          setState(() {
            _currentStep = ChordStep.practicing;
          });
        }
      });
    }

    try {
      await _audioPlayer.play(AssetSource(_currentChord.audioAsset));
    } catch (e) {
      debugPrint('Error playing chord sound: $e');
    }
  }

  void _startListening() {
    setState(() {
      _isVerifying = true;
    });
    _micPulseController.repeat(reverse: true);

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          if (_currentChordIndex == basicChords.length - 1) {
            _isLessonCompleted = true;
            _confettiController.play();
          }
          _currentStep = ChordStep.success;
          // Unlock next chord if this was the current limit
          if (_currentChordIndex == _unlockedChordIndex &&
              _currentChordIndex < basicChords.length - 1) {
            _unlockedChordIndex++;
            _confettiController.play();
          }
        });
        _micPulseController.stop();
        _audioPlayer.play(AssetSource('audio/correct.mp3')).catchError((_) {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          const FloatingNotesBackground(),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.vibrantPurple,
                AppColors.electricBlue,
                AppColors.cyanBright,
                AppColors.warningYellow,
              ],
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        _buildFadeSlideTransition(
                          delay: 0.2,
                          child: _buildChordTitleWithNavigation(),
                        ),
                        const SizedBox(height: 30),
                        _buildFadeSlideTransition(
                          delay: 0.4,
                          child: _buildDiagramCard(),
                        ),
                        const SizedBox(height: 30),
                        _buildFadeSlideTransition(
                          delay: 0.6,
                          child: _buildInstructionCard(),
                        ),
                        const SizedBox(height: 40),
                        _buildFadeSlideTransition(
                          delay: 0.8,
                          child: _buildActionButtons(),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_currentStep == ChordStep.success) _buildSuccessOverlay(),
        ],
      ),
    );
  }

  Widget _buildFadeSlideTransition({
    required double delay,
    required Widget child,
  }) {
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(
        delay,
        (delay + 0.4).clamp(0.0, 1.0),
        curve: Curves.easeOutBack,
      ),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - animation.value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white70),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Text(
              'Práctica de Acordes',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildChordTitleWithNavigation() {
    return Column(
      children: [
        Text(
          'Acorde de ${_currentChord.name}',
          style: GoogleFonts.outfit(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.vibrantPurple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.vibrantPurple.withOpacity(0.3)),
          ),
          child: Text(
            _currentChord.englishName,
            style: GoogleFonts.inter(
              color: AppColors.vibrantPurple,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDiagramCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withOpacity(0.5),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Center(
        child: ChordDiagram(
          key: ValueKey(_currentChordIndex),
          positions: _currentChord.positions,
          fingers: _currentChord.fingers,
          barreFret: _currentChord.barreFret,
          barreFrom: _currentChord.barreFrom,
          barreTo: _currentChord.barreTo,
        ),
      ),
    );
  }

  Widget _buildInstructionCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lightbulb_outline,
                color: AppColors.warningYellow,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'Cómo posicionar tus dedos:',
                style: GoogleFonts.outfit(
                  color: AppColors.warningYellow,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._currentChord.instructions
              .map((ins) => _buildFingerInstruction(ins))
              .toList(),
        ],
      ),
    );
  }

  Widget _buildFingerInstruction(String instruction) {
    if (instruction.contains(':')) {
      final parts = instruction.split(':');
      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '• ',
              style: TextStyle(
                color: AppColors.cyanBright,
                fontWeight: FontWeight.bold,
              ),
            ),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.inter(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(
                      text: '${parts[0]}: ',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(text: parts[1]),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(
              color: AppColors.cyanBright,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              instruction,
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        _buildActionButton(
          label: 'Escuchar Acorde',
          icon: Icons.volume_up,
          color:
              (_currentStep == ChordStep.positioning ||
                  _currentStep == ChordStep.practicing)
              ? AppColors.vibrantPurple
              : Colors.grey.withOpacity(0.3),
          onPressed:
              (_currentStep == ChordStep.positioning ||
                  _currentStep == ChordStep.practicing)
              ? _playSound
              : null,
          isLocked:
              _currentStep == ChordStep.listening ||
              _currentStep == ChordStep.success,
        ),
        const SizedBox(height: 16),
        _buildActionButton(
          label: _isVerifying ? 'Verificando...' : '¡Ahora inténtalo tú!',
          icon: Icons.mic,
          color: _currentStep == ChordStep.practicing
              ? AppColors.electricBlue
              : Colors.grey.withOpacity(0.3),
          onPressed: (_currentStep == ChordStep.practicing && !_isVerifying)
              ? _startListening
              : null,
          isPulse: _isVerifying,
          isLocked: _currentStep != ChordStep.practicing && !_isVerifying,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
    bool isPulse = false,
    bool isLocked = false,
  }) {
    return AnimatedBuilder(
      animation: _micPulseController,
      builder: (context, child) {
        double scale = 1.0;
        if (isPulse) {
          scale = 1.0 + (_micPulseController.value * 0.05);
        }
        return Transform.scale(
          scale: scale,
          child: Container(
            height: 64,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: isLocked
                  ? []
                  : [
                      BoxShadow(
                        color: color.withOpacity(0.35),
                        blurRadius: isPulse ? 25 : 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: isLocked ? Colors.white30 : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuccessOverlay() {
    return Positioned.fill(
      child: Stack(
        children: [
          // Semi-transparent background dim
          GestureDetector(
            onTap: () {
              setState(() {
                _currentStep = ChordStep.practicing;
                _isVerifying = false;
              });
            },
            child: Container(color: Colors.black.withOpacity(0.5)),
          ),

          // Bottom Panel (Feedback Panel)
          Align(
            alignment: Alignment.bottomCenter,
            child: _isLessonCompleted
                ? _buildFinalSummaryContent()
                : _buildSuccessFeedbackPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessFeedbackPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1B3B2B), // Deep success green
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border.all(color: AppColors.successGreen, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _buildJumpingMascot(size: 60),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¡ACORDE DOMINADO!',
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.successGreen,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'Has ejecutado ${_currentChord.name} perfectamente.',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _nextChord,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.successGreen,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 4,
              ),
              child: Text(
                'CONTINUAR',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinalSummaryContent() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 80),
            _buildJumpingMascot(size: 140),
            const SizedBox(height: 32),
            Text(
              '¡ERES UN MAESTRO!',
              style: GoogleFonts.outfit(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppColors.warningYellow,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Has completado todos los acordes mayores. Tu camino musical acaba de empezar de la mejor forma.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 48),
            _buildInteractiveChordsList(),
            const SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.warningYellow.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  '"La música es el lenguaje del alma. ¡Nunca dejes de tocar!"',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    color: AppColors.warningYellow,
                    fontStyle: FontStyle.italic,
                    fontSize: 18,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 60),
            _buildFadeSlideTransition(
              delay: 0.8,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cyanBright,
                    minimumSize: const Size(double.infinity, 70),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35),
                    ),
                    elevation: 15,
                    shadowColor: AppColors.cyanBright.withOpacity(0.4),
                  ),
                  child: Text(
                    'VOLVER AL INICIO',
                    style: GoogleFonts.outfit(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveChordsList() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: basicChords.map((chord) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              try {
                await _audioPlayer.play(AssetSource(chord.audioAsset));
              } catch (_) {}
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.cyanBright.withOpacity(0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.vibrantPurple.withOpacity(0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  chord.name,
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildJumpingMascot({double size = 100}) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(0, -20 * (1 - (2 * value - 1).abs())),
          child: child,
        );
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.cyanBright, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.cyanBright.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Center(
          child: Icon(
            Icons.music_note_rounded,
            size: size * 0.7,
            color: AppColors.cyanBright,
          ),
        ),
      ),
    );
  }
}
