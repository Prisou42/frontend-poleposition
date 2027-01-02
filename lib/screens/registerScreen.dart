
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/authService.dart';
import '../services/authState.dart';
import '../widgets/turnstile_captcha.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService authService = AuthService();
  final formKey = GlobalKey<FormState>();

  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool acceptTerms = false;
  bool obscurePassword = true;
  bool isLoading = false;

  String captchaToken = '';
  Key captchaWidgetKey = UniqueKey();

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> handleRegister() async {
    if (isLoading) return;

    if (!formKey.currentState!.validate()) return;

    if (!acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tu dois accepter les conditions d’utilisation.',
          ),
        ),
      );
      return;
    }

    if (captchaToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Merci de valider la vérification de sécurité.',
          ),
        ),
      );
      return;
    }

    final token = captchaToken;

    setState(() {
      isLoading = true;
      captchaToken = '';
    });

    bool registrationCompleted = false;

    try {
      await authService.register(
        username: usernameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        acceptTerms: acceptTerms,
        captchaToken: token,
      );

      await authState.refresh();

      if (!mounted) return;

      if (!authState.isAuthenticated) {
        throw Exception(
          'Compte créé, mais impossible de récupérer la session.',
        );
      }

      registrationCompleted = true;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compte créé avec succès !'),
        ),
      );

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
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;

          if (!registrationCompleted) {
            captchaToken = '';
            captchaWidgetKey = UniqueKey();
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un compte'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),

                // LOGO POLEPOSITION
                Center(
                  child: Image.asset(
                    'assets/images/poleposition_logo.png',
                    width: 110,
                    height: 110,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Rejoins la grille de départ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Crée ton compte PolePosition',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 28),

                TextFormField(
                  controller: usernameController,
                  enabled: !isLoading,
                  decoration: const InputDecoration(
                    labelText: 'Nom d’utilisateur',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Entre un nom d’utilisateur.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: emailController,
                  enabled: !isLoading,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Adresse e-mail',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';

                    if (!RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(email)) {
                      return 'Adresse e-mail invalide.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: passwordController,
                  enabled: !isLoading,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: isLoading
                          ? null
                          : () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.length < 8) {
                      return 'Minimum 8 caractères.';
                    }

                    if (!RegExp(r'[0-9]').hasMatch(value)) {
                      return 'Ajoute au moins un chiffre.';
                    }

                    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(value)) {
                      return 'Ajoute au moins un caractère spécial.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: confirmPasswordController,
                  enabled: !isLoading,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirmer le mot de passe',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Entre un mot de passe.';
                    }

                    if (value != passwordController.text) {
                      return 'Les mots de passe ne correspondent pas.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                CheckboxListTile(
                  value: acceptTerms,
                  onChanged: isLoading
                      ? null
                      : (value) {
                          setState(() {
                            acceptTerms = value ?? false;
                          });
                        },
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'J’accepte les conditions d’utilisation et la politique de confidentialité.',
                  ),
                  contentPadding: EdgeInsets.zero,
                ),

                const SizedBox(height: 20),

                const Text(
                  'Vérification de sécurité',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 12),

                Center(
                  child: TurnstileCaptcha(
                    key: captchaWidgetKey,
                    onTokenReceived: (token) {
                      if (!mounted) return;

                      setState(() {
                        captchaToken = token;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: isLoading ? null : handleRegister,
                  child: isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Créer mon compte'),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => context.go('/login'),
                  child: const Text(
                    'Déjà un compte ? Connecte-toi',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
