import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/wav_generator.dart';

class MetronomeScreen extends StatefulWidget {
  const MetronomeScreen({super.key});

  @override
  State<MetronomeScreen> createState() => _MetronomeScreenState();
}

class _MetronomeScreenState extends State<MetronomeScreen>
    with SingleTickerProviderStateMixin {
  int _bpm = 80;
  int _beatsPerMeasure = 4;
  int _currentBeat = 0;
  bool _isPlaying = false;
  Timer? _timer;
  final Stopwatch _stopwatch = Stopwatch();
  int _nextExpectedMs = 0;

  final AudioPlayer _accentPlayer = AudioPlayer();
  final AudioPlayer _beatPlayer = AudioPlayer();
  String? _accentPath;
  String? _beatPath;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  static const int _minBpm = 20;
  static const int _maxBpm = 300;

  final List<Map<String, dynamic>> _tempos = [
    {'name': 'Largo', 'range': '40–60', 'min': 40, 'max': 60},
    {'name': 'Adagio', 'range': '61–76', 'min': 61, 'max': 76},
    {'name': 'Andante', 'range': '77–108', 'min': 77, 'max': 108},
    {'name': 'Moderato', 'range': '109–120', 'min': 109, 'max': 120},
    {'name': 'Allegro', 'range': '121–168', 'min': 121, 'max': 168},
    {'name': 'Presto', 'range': '169–200', 'min': 169, 'max': 200},
    {'name': 'Prestissimo', 'range': '200+', 'min': 200, 'max': 300},
  ];

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.18,
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeOut));

    _initSounds();
  }

  Future<void> _initSounds() async {
    final dir = await getTemporaryDirectory();

    final accentFile = File('${dir.path}/metro_accent.wav');
    await accentFile.writeAsBytes(
      generateClickWav(frequency: 1200, durationMs: 40),
    );
    _accentPath = accentFile.path;

    final beatFile = File('${dir.path}/metro_beat.wav');
    await beatFile.writeAsBytes(
      generateClickWav(frequency: 900, durationMs: 40),
    );
    _beatPath = beatFile.path;

    await _accentPlayer.setVolume(1.0);
    await _beatPlayer.setVolume(0.75);

    // Pre-load sources so first play has no file-open latency
    await _accentPlayer.setSource(DeviceFileSource(_accentPath!));
    await _beatPlayer.setSource(DeviceFileSource(_beatPath!));
  }

  @override
  void dispose() {
    _stopLoop();
    _pulseController.dispose();
    _accentPlayer.dispose();
    _beatPlayer.dispose();
    super.dispose();
  }

  int get _intervalMs => (60000 / _bpm).round();

  // ---------- Self-correcting timer loop ----------

  void _startLoop() {
    _stopwatch.reset();
    _stopwatch.start();
    _nextExpectedMs = 0;
    _scheduleNextTick();
  }

  void _stopLoop() {
    _timer?.cancel();
    _timer = null;
    _stopwatch.stop();
  }

  void _scheduleNextTick() {
    _nextExpectedMs += _intervalMs;
    final elapsed = _stopwatch.elapsedMilliseconds;
    final delay = (_nextExpectedMs - elapsed).clamp(0, _intervalMs);
    _timer = Timer(Duration(milliseconds: delay), _onTick);
  }

  void _onTick() {
    if (!_isPlaying) return;
    _tick();
    _scheduleNextTick();
  }

  // ------------------------------------------------

  void _togglePlay() {
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      _currentBeat = 0;
      _tick(); // immediate first beat
      _startLoop();
    } else {
      _stopLoop();
      setState(() => _currentBeat = 0);
    }
  }

  void _tick() {
    setState(() {
      _currentBeat = (_currentBeat % _beatsPerMeasure) + 1;
    });
    _pulseController.forward(from: 0);

    // Play click: high pitch on beat 1 (accent), lower on the rest
    if (_currentBeat == 1 && _accentPath != null) {
      _accentPlayer.play(DeviceFileSource(_accentPath!));
    } else if (_beatPath != null) {
      _beatPlayer.play(DeviceFileSource(_beatPath!));
    }
  }

  void _setBpm(int bpm) {
    setState(() => _bpm = bpm.clamp(_minBpm, _maxBpm));
    if (_isPlaying) {
      _stopLoop();
      _startLoop();
    }
  }

  String get _currentTempoName {
    for (final t in _tempos) {
      if (_bpm >= (t['min'] as int) && _bpm <= (t['max'] as int)) {
        return t['name'] as String;
      }
    }
    return 'Personalizado';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Text(
                'Metrónomo',
                style: GoogleFonts.outfit(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _currentTempoName,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: AppColors.cyanBright,
                ),
              ),
              const SizedBox(height: 20),

              // Beat indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_beatsPerMeasure, (i) {
                  final beatNum = i + 1;
                  final isActive = _isPlaying && _currentBeat == beatNum;
                  final isAccent = beatNum == 1;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 80),
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: isActive ? 22 : 16,
                    height: isActive ? 22 : 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive
                          ? (isAccent
                                ? AppColors.brightOrange
                                : AppColors.cyanBright)
                          : Colors.white.withValues(alpha: 0.15),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color:
                                    (isAccent
                                            ? AppColors.brightOrange
                                            : AppColors.cyanBright)
                                        .withValues(alpha: 0.5),
                                blurRadius: 12,
                              ),
                            ]
                          : null,
                    ),
                  );
                }),
              ),

              const SizedBox(height: 24),

              // BPM display + animated pulse circle (tap to play/stop)
              Center(
                child: GestureDetector(
                  onTap: _togglePlay,
                  child: ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            (_isPlaying
                                    ? AppColors.vibrantPurple
                                    : AppColors.electricBlue)
                                .withValues(alpha: 0.85),
                            AppColors.electricBlue.withValues(alpha: 0.4),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                (_isPlaying
                                        ? AppColors.vibrantPurple
                                        : AppColors.electricBlue)
                                    .withValues(alpha: 0.4),
                            blurRadius: _isPlaying ? 40 : 20,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_bpm',
                            style: GoogleFonts.outfit(
                              fontSize: 56,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'BPM',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                              letterSpacing: 3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Icon(
                            _isPlaying
                                ? Icons.stop_circle_outlined
                                : Icons.play_circle_outline,
                            color: Colors.white54,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // BPM Slider
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.vibrantPurple,
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                  thumbColor: Colors.white,
                  overlayColor: AppColors.vibrantPurple.withValues(alpha: 0.2),
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 10,
                  ),
                  trackHeight: 4,
                ),
                child: Slider(
                  value: _bpm.toDouble(),
                  min: _minBpm.toDouble(),
                  max: _maxBpm.toDouble(),
                  onChanged: (val) => _setBpm(val.round()),
                ),
              ),

              // BPM adjust buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _bpmButton(Icons.remove, () => _setBpm(_bpm - 5)),
                  const SizedBox(width: 12),
                  _bpmButton(
                    Icons.remove,
                    () => _setBpm(_bpm - 1),
                    small: true,
                  ),
                  const SizedBox(width: 24),
                  _bpmButton(Icons.add, () => _setBpm(_bpm + 1), small: true),
                  const SizedBox(width: 12),
                  _bpmButton(Icons.add, () => _setBpm(_bpm + 5)),
                ],
              ),

              const SizedBox(height: 20),

              // Beats per measure
              Text(
                'Compás',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [2, 3, 4, 6, 7, 8].map((beats) {
                  final isSelected = _beatsPerMeasure == beats;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _beatsPerMeasure = beats;
                          _currentBeat = 0;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.vibrantPurple
                              : AppColors.surfaceDark,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.vibrantPurple
                                : Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$beats',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Tempo preset — dropdown
              Text(
                'Tempo',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Map<String, dynamic>>(
                    value: _tempos.firstWhere(
                      (t) =>
                          _bpm >= (t['min'] as int) &&
                          _bpm <= (t['max'] as int),
                      orElse: () => _tempos[2],
                    ),
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceDark,
                    iconEnabledColor: AppColors.textSecondary,
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                    items: _tempos.map((t) {
                      return DropdownMenuItem<Map<String, dynamic>>(
                        value: t,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              t['name'] as String,
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              t['range'] as String,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (t) {
                      if (t == null) return;
                      final mid = ((t['min'] as int) + (t['max'] as int)) ~/ 2;
                      setState(() => _bpm = mid.clamp(_minBpm, _maxBpm));
                      if (_isPlaying) {
                        _stopLoop();
                        _startLoop();
                      }
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bpmButton(IconData icon, VoidCallback onTap, {bool small = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: small ? 36 : 48,
        height: small ? 36 : 48,
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Icon(icon, color: Colors.white, size: small ? 16 : 20),
      ),
    );
  }
}
