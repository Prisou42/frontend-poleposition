import '../widgets/pole_position_drawer.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:untitled/services/notifcationService.dart';

import '../widgets/polePositionAppBar.dart';
import '../services/authService.dart';
import '../services/authState.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  final AuthService _authService = AuthService();

  final TextEditingController _usernameController =
      TextEditingController();

  final TextEditingController _currentPasswordController =
      TextEditingController();

  final TextEditingController _newPasswordController =
      TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isUpdatingUsername = false;
  bool _isUpdatingPassword = false;

  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  bool _notificationsEnabled = false;
  bool _isUpdatingNotifications = false;

  // ----------------------------------
  // INITIALISATION
  // ----------------------------------

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _usernameController.text =
        authState.currentUser?['username'] ?? '';

    _loadNotificationStatus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadNotificationStatus();
    }
  }

  Future<void> _loadNotificationStatus() async {
  try {
    final enabled = await NotificationService.refreshStatus();

    if (!mounted) return;

    setState(() {
      _notificationsEnabled = enabled;
    });
  } catch (error) {
    debugPrint('FCM STATUS ERROR: $error');
  }
}

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _usernameController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  // ----------------------------------
  // MESSAGES
  // ----------------------------------

  void _showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.green,
      ),
    );
  }

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  // ----------------------------------
  // NOTIFICATIONS
  // ----------------------------------

  Future<void> _toggleNotifications(bool enabled) async {
    if (_isUpdatingNotifications) return;

    setState(() {
      _isUpdatingNotifications = true;
    });

    try {
      final success =
          await NotificationService.setNotificationsEnabled(enabled);

      if (!mounted) return;

      if (success) {
        setState(() {
          _notificationsEnabled = enabled;
        });

        _showMessage(
          enabled
              ? 'Notifications activées.'
              : 'Notifications désactivées.',
        );
      } else {
        setState(() {
          _notificationsEnabled = false;
        });

        final status = await Permission.notification.status;

        if (!mounted) return;

        if (status.isPermanentlyDenied) {
          _showNotificationSettingsDialog();
        } else {
          _showMessage(
            'Tu dois autoriser les notifications pour les activer.',
            error: true,
          );
        }
      }
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        _errorMessage(error),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingNotifications = false;
        });
      }
    }
  }

  void _showNotificationSettingsDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Autorisation nécessaire'),
        content: const Text(
          'Les notifications sont bloquées dans les paramètres '
          'de ton téléphone. Pour les recevoir, autorise-les '
          'dans les paramètres de PolePosition.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Plus tard'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await openAppSettings();
            },
            child: const Text('Ouvrir les paramètres'),
          ),
        ],
      ),
    );
  }

  // ----------------------------------
  // MODIFICATION DU NOM D'UTILISATEUR
  // ----------------------------------

  Future<void> _updateUsername() async {
    final username = _usernameController.text.trim();

    if (username.length < 3 || username.length > 30) {
      _showMessage(
        'Le pseudo doit contenir entre 3 et 30 caractères.',
        error: true,
      );
      return;
    }

    setState(() {
      _isUpdatingUsername = true;
    });

    try {
      final updatedUser =
          await _authService.updateUsername(username);

      authState.updateUser(updatedUser);

      if (!mounted) return;

      _showMessage('Nom d’utilisateur modifié avec succès.');
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        _errorMessage(error),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingUsername = false;
        });
      }
    }
  }

  // ----------------------------------
  // MODIFICATION DU MOT DE PASSE
  // ----------------------------------

  Future<void> _updatePassword() async {
    final currentPassword = _currentPasswordController.text;
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (currentPassword.isEmpty) {
      _showMessage(
        'Entre ton mot de passe actuel.',
        error: true,
      );
      return;
    }

    if (newPassword.length < 12 ||
        !RegExp(r'[A-Z]').hasMatch(newPassword) ||
        !RegExp(r'[0-9]').hasMatch(newPassword) ||
        !RegExp(r'[^A-Za-z0-9\s]').hasMatch(newPassword)) {
      _showMessage(
        'Le nouveau mot de passe ne respecte pas les exigences de sécurité.',
        error: true,
      );
      return;
    }

    if (newPassword != confirmPassword) {
      _showMessage(
        'Les deux nouveaux mots de passe ne correspondent pas.',
        error: true,
      );
      return;
    }

    setState(() {
      _isUpdatingPassword = true;
    });

    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (!mounted) return;

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      _showMessage('Mot de passe modifié avec succès.');
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        _errorMessage(error),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingPassword = false;
        });
      }
    }
  }

  // ----------------------------------
  // CHAMP MOT DE PASSE
  // ----------------------------------

  Widget _passwordField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText
                ? Icons.visibility_off
                : Icons.visibility,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }

  // ----------------------------------
  // INTERFACE
  // ----------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        drawer: const PolePositionDrawer(),


      appBar: const PolePositionAppBar(
        title: 'Paramètres',
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PROFIL

            const Text(
              'Nom d’utilisateur',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Modifie le nom affiché sur ton compte PolePosition.',
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _usernameController,
              maxLength: 30,
              decoration: const InputDecoration(
                labelText: 'Nouveau nom d’utilisateur',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isUpdatingUsername
                    ? null
                    : _updateUsername,
                child: _isUpdatingUsername
                    ? const CircularProgressIndicator()
                    : const Text('Enregistrer le pseudo'),
              ),
            ),

            const SizedBox(height: 36),

            const Divider(),

            const SizedBox(height: 24),

            // NOTIFICATIONS

            const Text(
              'Notifications',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Choisis si tu souhaites recevoir les notifications '
              'de PolePosition concernant l’actualité et la Formule 1.',
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.withValues(alpha: 0.25),
                ),
              ),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Activer les notifications',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  _notificationsEnabled
                      ? 'Tu recevras les notifications PolePosition.'
                      : 'Les notifications sont désactivées.',
                ),
                value: _notificationsEnabled,
                activeThumbColor: Colors.red,
                onChanged: _isUpdatingNotifications
                    ? null
                    : _toggleNotifications,
                secondary: Icon(
                  Icons.notifications_active_outlined,
                  color: _notificationsEnabled
                      ? Colors.red
                      : Colors.grey,
                ),
              ),
            ),

            if (_isUpdatingNotifications)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(
                  color: Colors.red,
                ),
              ),

            const SizedBox(height: 36),

            const Divider(),

            const SizedBox(height: 24),

            // MOT DE PASSE

            const Text(
              'Sécurité du compte',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Modifie ton mot de passe pour sécuriser ton compte.',
            ),

            const SizedBox(height: 20),

            _passwordField(
              label: 'Mot de passe actuel',
              controller: _currentPasswordController,
              obscureText: _obscureCurrentPassword,
              onToggle: () {
                setState(() {
                  _obscureCurrentPassword =
                      !_obscureCurrentPassword;
                });
              },
            ),

            const SizedBox(height: 16),

            _passwordField(
              label: 'Nouveau mot de passe',
              controller: _newPasswordController,
              obscureText: _obscureNewPassword,
              onToggle: () {
                setState(() {
                  _obscureNewPassword =
                      !_obscureNewPassword;
                });
              },
            ),

            const SizedBox(height: 8),

            const Text(
              'Minimum 12 caractères, une majuscule, '
              'un chiffre et un caractère spécial.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 16),

            _passwordField(
              label: 'Confirmer le nouveau mot de passe',
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              onToggle: () {
                setState(() {
                  _obscureConfirmPassword =
                      !_obscureConfirmPassword;
                });
              },
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isUpdatingPassword
                    ? null
                    : _updatePassword,
                child: _isUpdatingPassword
                    ? const CircularProgressIndicator()
                    : const Text('Modifier le mot de passe'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
