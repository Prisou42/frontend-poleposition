
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/authService.dart';
import '../services/authState.dart';
import 'FormScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService authService = AuthService();

  Future<void> handleLogin(String email, String password) async {
    try {
      await authService.login(email, password);

      // Récupération du profil et des favoris
      await authState.refresh();

      if (!mounted) return;

      if (!authState.isAuthenticated) {
        throw Exception(
          'Impossible de récupérer votre session.',
        );
      }

      context.go('/');
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 30),

              // LOGO POLEPOSITION
              Center(
                child: Image.asset(
                  'assets/images/poleposition_logo.png',
                  width: 125,
                  height: 125,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Bienvenue sur PolePosition',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Toute la F1. Toute la passion.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 35),

              MyForm(
                onLogin: handleLogin,
              ),

              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    context.go('/forgot-password');
                  },
                  child: const Text(
                    'Mot de passe oublié ?',
                  ),
                ),
              ),

              const SizedBox(height: 20),

              TextButton(
                onPressed: () {
                  context.go('/register');
                },
                child: const Text(
                  'Pas encore de compte ? Inscris-toi',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
