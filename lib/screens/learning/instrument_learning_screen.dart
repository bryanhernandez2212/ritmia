import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../theme/app_colors.dart';
import '../../services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InstrumentLearningScreen extends StatefulWidget {
  const InstrumentLearningScreen({super.key});

  @override
  State<InstrumentLearningScreen> createState() => _InstrumentLearningScreenState();
}

class _InstrumentLearningScreenState extends State<InstrumentLearningScreen> {
  String? _selectedPart;
  final Set<String> _exploredParts = {};
  bool _isSaving = false;

  final Map<String, Map<String, String>> _partInfo = {
    'clavijero': {
       'title': 'Clavijero',
       'description': 'Situado en el extremo del mástil. Contiene las clavijas que permiten tensar o soltar las cuerdas para afinar el instrumento.',
       'tip': 'Gira con cuidado, un exceso de tensión puede romper la cuerda.',
    },
    'mastil': {
       'title': 'Mástil y Diapasón',
       'description': 'Es la pieza alargada donde se pisan las cuerdas. Los trastes (barras de metal) dividen las notas.',
       'tip': 'Mantén tus dedos cerca del traste para un sonido limpio.',
    },
    'boca': {
       'title': 'Boca',
       'description': 'Es el agujero circular en el centro del cuerpo por donde sale el sonido amplificado.',
       'tip': 'Es el corazón de la proyección acústica.',
    },
    'puente': {
       'title': 'Puente',
       'description': 'Sujeta las cuerdas al cuerpo de la guitarra y transmite sus vibraciones a la tapa armónica.',
       'tip': 'Asegúrate de que las cuedas estén bien ancladas aquí.',
    },
    'cuerpo': {
       'title': 'Cuerpo / Caja de Resonancia',
       'description': 'La parte más grande. Su función es amplificar físicamente la vibración de las cuerdas.',
       'tip': 'La madera influye mucho en el timbre único de tu guitarra.',
    },
  };

  void _onPartSelected(String partId) {
    setState(() {
      _selectedPart = partId;
      _exploredParts.add(partId);
    });
  }

  Future<void> _completeTask() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);
    await FirebaseService().completeLevel(user.uid, 2); // Level 2: Instrument Learning
    await FirebaseService().addExperience(user.uid, 50);
    
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool allExplored = _exploredParts.length >= _partInfo.length;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Conoce tu Guitarra',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                '${_exploredParts.length}/${_partInfo.length}',
                style: GoogleFonts.inter(
                  color: AppColors.brightOrange,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 3D Model Viewer
          ModelViewer(
            backgroundColor: AppColors.backgroundDark,
            src: 'https://modelviewer.dev/shared-assets/models/Guitar.glb', 
            alt: "Una guitarra acústica en 3D",
            ar: false,
            autoRotate: false,
            cameraControls: true,
            touchAction: TouchAction.panY,
            shadowIntensity: 1,
            exposure: 1,
          ),

          // Hotspots Overlay (Invisible buttons over the 3D model)
          // Note: In refined versions we use the <model-viewer> attributes, 
          // here we use positioned buttons as a robust fallback for the prototype.
          _buildHotspotOverlay(),

          // Selection Info Panel
          if (_selectedPart != null)
            _buildInfoPanel(),

          // Bottom Action Button
          if (allExplored)
            Positioned(
              bottom: 40,
              left: 40,
              right: 40,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _completeTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brightOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        '¡ENTENDIDO! FINALIZAR',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHotspotOverlay() {
    return Stack(
      children: [
        // Positioning hotspots approximately relative to the screen 
        // since coordinate-based hotspots in model_viewer_plus are HTML-based.
        _buildPositionedHotspot('clavijero', top: 0.15, left: 0.5),
        _buildPositionedHotspot('mastil', top: 0.35, left: 0.5),
        _buildPositionedHotspot('boca', top: 0.58, left: 0.5),
        _buildPositionedHotspot('puente', top: 0.72, left: 0.5),
        _buildPositionedHotspot('cuerpo', top: 0.65, left: 0.3),
      ],
    );
  }

  Widget _buildPositionedHotspot(String id, {required double top, required double left}) {
    final bool isSelected = _selectedPart == id;
    final bool isExplored = _exploredParts.contains(id);

    return Align(
      alignment: Alignment(left * 2 - 1, top * 2 - 1),
      child: GestureDetector(
        onTap: () => _onPartSelected(id),
        child: Container(
          width: 44, // Larger tap area
          height: 44,
          alignment: Alignment.center,
          color: Colors.transparent,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected 
                  ? AppColors.electricBlue 
                  : (isExplored ? Colors.white.withOpacity(0.5) : AppColors.brightOrange),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: (isSelected ? AppColors.electricBlue : AppColors.brightOrange).withOpacity(0.6),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ],
            ),
            child: const Icon(Icons.info_outline, size: 14, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoPanel() {
    final info = _partInfo[_selectedPart]!;
    
    return Positioned(
      bottom: 120,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.electricBlue.withOpacity(0.5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  info['title']!,
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.electricBlue,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _selectedPart = null),
                  icon: const Icon(Icons.close, color: Colors.white54),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              info['description']!,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: Colors.white,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.brightOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.brightOrange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'TIP: ${info['tip']}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.brightOrange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
