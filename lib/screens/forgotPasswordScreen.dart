
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/authService.dart';
import '../widgets/turnstile_captcha.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  final AuthService _authService = AuthService();

  final TextEditingController _emailController =
      TextEditingController();

  bool _isLoading = false;
  String _captchaToken = '';

  Future<void> _sendResetEmail() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();

    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
            .hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez saisir une adresse e-mail valide.',
          ),
        ),
      );
      return;
    }

    if (_captchaToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez valider le CAPTCHA avant de continuer.',
          ),
        ),
      );
      return;
    }

    final token = _captchaToken;

    setState(() {
      _isLoading = true;
      _captchaToken = '';
    });

    try {
      await _authService.forgotPassword(
        email: email,
        captchaToken: token,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Si cette adresse possède un compte, un e-mail de réinitialisation sera envoyé.',
          ),
        ),
      );

      context.go('/login');
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mot de passe oublié'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),

              const Icon(
                Icons.lock_reset,
                size: 70,
              ),

              const SizedBox(height: 25),

              const Text(
                'Réinitialiser mon mot de passe',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Saisis ton adresse e-mail. Si elle correspond à un compte, tu recevras un lien pour choisir un nouveau mot de passe.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Adresse e-mail',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),

              const SizedBox(height: 25),

              Center(
                child: TurnstileCaptcha(
                  onTokenReceived: (token) {
                    if (!mounted) return;

                    setState(() {
                      _captchaToken = token;
                    });
                  },
                ),
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed:
                    _isLoading ? null : _sendResetEmail,
                child: _isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Envoyer le lien'),
              ),

              const SizedBox(height: 15),

              TextButton(
                onPressed: _isLoading
                    ? null
                    : () => context.go('/login'),
                child: const Text('Retour à la connexion'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
