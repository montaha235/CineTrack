
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class AuthService {
  static Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    // Supprimer les informations de connexion
    await prefs.remove('jwt_token');
    await prefs.remove('user_email');
    await prefs.remove('user_id');

    if (!context.mounted) return;

    // Retourner à la page Login
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
      (route) => false,
    );
  }
}
