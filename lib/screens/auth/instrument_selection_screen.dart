import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../services/firebase_service.dart';

class InstrumentSelectionScreen extends StatefulWidget {
  const InstrumentSelectionScreen({super.key});

  @override
  State<InstrumentSelectionScreen> createState() => _InstrumentSelectionScreenState();
}

class _InstrumentSelectionScreenState extends State<InstrumentSelectionScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  String? _selectedInstrument;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _instruments = [
    {'name': 'Guitarra', 'icon': Icons.music_note},
    {'name': 'Bajo Eléctrico', 'icon': Icons.speaker},
    {'name': 'Guitarra Eléctrica', 'icon': Icons.electric_bolt},
    {'name': 'Bajo Quinto', 'icon': Icons.library_music},
  ];

  Future<void> _saveSelection() async {
    if (_selectedInstrument == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      final user = await _firebaseService.getCurrentUser();
      if (user != null) {
        await _firebaseService.updateUserInstrument(user.uid, _selectedInstrument!);
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/welcome');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar. Inténtalo de nuevo.', style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Text(
                '¿Qué instrumento quieres aprender?',
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Podrás cambiar o agregar más instrumentos más adelante en tu perfil.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: _instruments.length,
                  itemBuilder: (context, index) {
                    final instrument = _instruments[index];
                    final isSelected = _selectedInstrument == instrument['name'];
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedInstrument = instrument['name'] as String;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? AppColors.vibrantPurple.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected 
                                ? AppColors.vibrantPurple 
                                : Colors.white.withValues(alpha: 0.1),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              instrument['icon'] as IconData,
                              size: 48,
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              instrument['name'] as String,
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? Colors.white : AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: (_selectedInstrument == null || _isLoading) ? null : _saveSelection,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.electricBlue,
                  disabledBackgroundColor: Colors.white.withValues(alpha: 0.1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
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
                        'Continuar',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _selectedInstrument == null 
                              ? AppColors.textSecondary 
                              : Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
