import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthController extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  bool _isLoading = false;
  String? _errorMessage;
  bool _isLoginMode = true;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoginMode => _isLoginMode;

  void toggleMode() {
    _isLoginMode = !_isLoginMode;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<String?> submitAuth(String email, String password, [String? username]) async {
    _setLoading(true);
    try {
      if (_isLoginMode) {
        await _firebaseService.signInWithEmail(email, password);
      } else {
        await _firebaseService.registerWithEmail(email, password, username ?? '');
      }
      
      final user = await _firebaseService.getCurrentUser();
      if (user != null) {
        final profile = await _firebaseService.getUserProfile(user.uid);
        if (profile != null) {
          if (profile.instruments.isEmpty) {
            _setLoading(false);
            return '/instrument-selection';
          }
          if (profile.age == null || profile.skillLevel == null) {
            _setLoading(false);
            return '/welcome';
          }
        }
      }
      
      _setLoading(false);
      return '/beginner';
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getFriendlyErrorMessage(e.code);
      _setLoading(false);
      return null;
    } catch (e) {
      _errorMessage = 'Ocurrió un error inesperado. Inténtalo de nuevo.';
      _setLoading(false);
      return null;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _getFriendlyErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No se encontró un usuario con ese correo.';
      case 'wrong-password':
        return 'Contraseña incorrecta.';
      case 'email-already-in-use':
        return 'El correo ya está registrado.';
      case 'invalid-email':
        return 'El formato del correo es inválido.';
      case 'weak-password':
        return 'La contraseña es demasiado débil.';
      case 'invalid-credential':
        return 'Las credenciales proporcionadas son incorrectas.';
      default:
        return 'Error de autenticación. Verifica tus datos.';
    }
  }
}
