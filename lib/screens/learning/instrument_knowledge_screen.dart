import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../widgets/floating_notes.dart';

class InstrumentKnowledgeScreen extends StatefulWidget {
  const InstrumentKnowledgeScreen({super.key});

  @override
  State<InstrumentKnowledgeScreen> createState() =>
      _InstrumentKnowledgeScreenState();
}

class _InstrumentKnowledgeScreenState extends State<InstrumentKnowledgeScreen> {
  final PageController _pageController = PageController();
  int _currentPhase = 0;
  final int _totalPhases = 4;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPhase() {
    if (_currentPhase < _totalPhases - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      Navigator.pop(context);
    }
  }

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
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF1E1E2C),
                  AppColors.backgroundDark,
                  const Color(0xFF121218),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
          const FloatingNotesBackground(),

          SafeArea(
            child: Column(
              children: [
                _buildProgressBar(),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() {
                        _currentPhase = index;
                      });
                    },
                    children: [
                      _Phase1Intro(onNext: _nextPhase),
                      _Phase2Interactive(onNext: _nextPhase),
                      _Phase3Quiz(onNext: _nextPhase),
                      _Phase4Types(onNext: _nextPhase),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Back button
          Positioned(
            top: 20,
            left: 20,
            child: SafeArea(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 25),
      child: Stack(
        children: [
          Container(
            height: 12,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            height: 12,
            width:
                (MediaQuery.of(context).size.width - 120) *
                ((_currentPhase + 1) / _totalPhases),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.electricBlue, AppColors.cyanBright],
              ),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cyanBright.withOpacity(0.4),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Phase1Intro extends StatelessWidget {
  final VoidCallback onNext;
  const _Phase1Intro({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark.withOpacity(0.8),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text('🎸', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 20),
                Text(
                  '¿Qué es la guitarra?',
                  style: GoogleFonts.outfit(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'La guitarra es un instrumento de cuerda que produce sonido al vibrar sus cuerdas. Se usa en muchos estilos: pop, rock, música regional, clásica, etc.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          _ActionButton(
            label: '¡ENTENDIDO!',
            onTap: onNext,
            color: AppColors.electricBlue,
          ),
        ],
      ),
    );
  }
}

class _Phase2Interactive extends StatefulWidget {
  final VoidCallback onNext;
  const _Phase2Interactive({required this.onNext});

  @override
  State<_Phase2Interactive> createState() => _Phase2InteractiveState();
}

class _Phase2InteractiveState extends State<_Phase2Interactive> {
  String _selectedPart = '';
  String _partDescription = 'Toca las partes de la guitarra para conocer más';
  double _scale = 1.0;
  Offset _offset = Offset.zero;

  // This map makes it easy for the user to adjust the hot-spots for ANY new image.
  // The offsets are relative to the center of the image.
  final Map<String, Map<String, dynamic>> _partsInfo = {
    'Cabeza': {
      'desc': 'Aquí están las clavijas que sirven para afinar las cuerdas.',
      'zoom': 2.2,
      'offset': Offset(0, 0.6),
    },
    'Mástil': {
      'desc': 'Parte larga donde van los trastes. Aquí colocas los dedos.',
      'zoom': 1.8,
      'offset': Offset(0, 0.2),
    },
    'Cuerpo': {
      'desc': 'Es la parte grande que amplifica el sonido naturalmente.',
      'zoom': 1.6,
      'offset': Offset(0, -0.4),
    },
    'Cuerdas': {
      'desc': 'Son las que vibran para crear el sonido (dedos o plumilla).',
      'zoom': 2.0,
      'offset': Offset(-0.2, -0.1),
    },
    'Boca': {
      'desc': 'Agujero que permite que el sonido salga con más fuerza.',
      'zoom': 2.4,
      'offset': Offset(0.05, -0.3),
    },
  };

  void _onPartTap(String part) {
    setState(() {
      if (_selectedPart == part) {
        _selectedPart = '';
        _partDescription = 'Toca las partes de la guitarra para conocer más';
        _scale = 1.0;
        _offset = Offset.zero;
      } else {
        _selectedPart = part;
        _partDescription = _partsInfo[part]!['desc'];
        _scale = _partsInfo[part]!['zoom'];
        _offset = _partsInfo[part]!['offset'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Text(
          'Explora tu Instrumento',
          style: GoogleFonts.outfit(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '✨ Toca los puntos para conocer detalles',
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        Expanded(
          child: ClipRect(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Boutique Background Glow - Moved to a static container for performance
                RepaintBoundary(
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.vibrantPurple.withOpacity(0.08),
                          blurRadius: 100,
                          spreadRadius: 30,
                        ),
                      ],
                    ),
                  ),
                ),

                // Main Interactive Asset Viewer
                RepaintBoundary(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 700),
                    curve: Curves
                        .easeOutCubic, // Smoother curve for lower-end devices
                    transform: Matrix4.identity()
                      ..translate(
                        _offset.dx * 300 * _scale,
                        _offset.dy * 300 * _scale,
                      )
                      ..scale(_scale),
                    alignment: Alignment.center,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // THE ASSET: Simply replace this Image.asset with your high-end illustration or 3D render
                        Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Image.asset(
                            'assets/images/classical_guitar_diagram.png',
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality
                                .medium, // Better performance than high
                          ),
                        ),

                        // Pro-Level Probes (Always sharp regardless of scale)
                        if (_selectedPart.isEmpty) ...[
                          _buildProProbe(top: 0.18, left: 0.5, label: 'Cabeza'),
                          _buildProProbe(top: 0.38, left: 0.5, label: 'Mástil'),
                          _buildProProbe(top: 0.65, left: 0.52, label: 'Boca'),
                          _buildProProbe(top: 0.8, left: 0.42, label: 'Cuerpo'),
                          _buildProProbe(
                            top: 0.58,
                            left: 0.6,
                            label: 'Cuerdas',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Reset Zoom Control
                if (_selectedPart.isNotEmpty)
                  Positioned(
                    top: 20,
                    right: 20,
                    child: GestureDetector(
                      onTap: () => _onPartTap(_selectedPart),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.zoom_out, color: Colors.white, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'VER TODO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Premium Info Box (Pro-Glassmorphism)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(24),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceDark.withOpacity(0.85),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _selectedPart.isNotEmpty
                    ? AppColors.cyanBright.withOpacity(0.4)
                    : Colors.white.withOpacity(0.08),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
                if (_selectedPart.isNotEmpty)
                  BoxShadow(
                    color: AppColors.cyanBright.withOpacity(0.1),
                    blurRadius: 40,
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    _selectedPart.isNotEmpty
                        ? _selectedPart.toUpperCase()
                        : 'INFORMACIÓN',
                    key: ValueKey(_selectedPart),
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      color: _selectedPart.isNotEmpty
                          ? AppColors.cyanBright
                          : AppColors.textSecondary,
                      letterSpacing: 2.5,
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _partDescription,
                  style: GoogleFonts.inter(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
          child: _ActionButton(
            label: 'SIGUIENTE',
            onTap: widget.onNext,
            color: AppColors.electricBlue,
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildProProbe({
    required double top,
    required double left,
    required String label,
  }) {
    return Positioned(
      top: top * 500,
      left: MediaQuery.of(context).size.width * left - 40,
      child: GestureDetector(
        onTap: () => _onPartTap(label),
        child: Column(
          children: [
            // Realistic Pulsing Dot
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 2),
              curve: Curves.easeInOut,
              builder: (context, value, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 24 + (value * 20),
                      height: 24 + (value * 20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.2 * (1 - value)),
                      ),
                    ),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: Text(
                label,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Phase3Quiz extends StatefulWidget {
  final VoidCallback onNext;
  const _Phase3Quiz({required this.onNext});

  @override
  State<_Phase3Quiz> createState() => _Phase3QuizState();
}

class _Phase3QuizState extends State<_Phase3Quiz> {
  int? _selectedIndex;
  bool? _isCorrect;

  final List<Map<String, dynamic>> _options = [
    {'label': 'Clavijas → Afinar', 'correct': true},
    {'label': 'Mástil → Amplificar', 'correct': false},
    {'label': 'Trastes → Producir sonido', 'correct': false},
  ];

  void _selectOption(int index) {
    if (_isCorrect != null) return;
    setState(() {
      _selectedIndex = index;
      _isCorrect = _options[index]['correct'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Mini Quiz',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '¿Qué parte de la guitarra sirve para afinar las cuerdas?',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 18, color: Colors.white),
          ),
          const SizedBox(height: 40),
          ...List.generate(_options.length, (index) {
            bool selected = _selectedIndex == index;
            Color borderColor = Colors.white10;
            if (selected) {
              borderColor = _isCorrect!
                  ? AppColors.successGreen
                  : AppColors.errorRed;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GestureDetector(
                onTap: () => _selectOption(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDark,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: borderColor, width: 2),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _options[index]['label'],
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (selected)
                        Icon(
                          _isCorrect! ? Icons.check_circle : Icons.cancel,
                          color: borderColor,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          if (_isCorrect != null)
            _ActionButton(
              label: _isCorrect! ? '¡CORRECTO!' : 'INTÉNTALO DE NUEVO',
              onTap: _isCorrect!
                  ? widget.onNext
                  : () => setState(() {
                      _selectedIndex = null;
                      _isCorrect = null;
                    }),
              color: _isCorrect! ? AppColors.successGreen : AppColors.errorRed,
            ),
        ],
      ),
    );
  }
}

class _Phase4Types extends StatelessWidget {
  final VoidCallback onNext;
  const _Phase4Types({required this.onNext});

  final List<Map<String, String>> _types = const [
    {
      'name': 'Guitarra Acústica',
      'icon': '🎼',
      'desc': 'Sonido natural, no necesita electricidad. Ideal para fogatas.',
    },
    {
      'name': 'Guitarra Eléctrica',
      'icon': '🎸',
      'desc': 'Necesita amplificador. La reina del rock y el pop.',
    },
    {
      'name': 'Guitarra Clásica',
      'icon': '🎶',
      'desc': 'Cuerdas de nylon. Sonido más suave y dulce.',
    },
    {
      'name': 'Electroacústica',
      'icon': '🤠',
      'desc': 'Mezcla de ambas. Puede conectarse o sonar natural.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Text(
          'Tipos de Guitarras',
          style: GoogleFonts.outfit(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: _types.length,
            itemBuilder: (context, index) {
              final type = _types[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Row(
                  children: [
                    Text(type['icon']!, style: const TextStyle(fontSize: 40)),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type['name']!,
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            type['desc']!,
                            style: GoogleFonts.inter(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: _ActionButton(
            label: 'TERMINAR MÓDULO',
            onTap: onNext,
            color: AppColors.brightOrange,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ActionButton({
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}
