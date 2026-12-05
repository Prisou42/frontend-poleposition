

import 'package:flutter/foundation.dart';
import 'authService.dart';

class AuthState extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool isAuthenticated = false;
  bool isLoading = true;
  bool favoritesSetupCompleted = false;

  // Informations du profil connecté
  Map<String, dynamic>? currentUser;

  Future<void> initialize() async {
    await refresh();
  }

  Future<void> refresh() async {
    isLoading = true;
    notifyListeners();

    try {
      final user = await _authService.getMe();

      currentUser = user;
      isAuthenticated = true;

      favoritesSetupCompleted =
          user['favorites_setup_completed'] == true;
    } catch (_) {
      await _authService.logoutLocal();

      isAuthenticated = false;
      favoritesSetupCompleted = false;
      currentUser = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Actualiser les informations du profil
  void updateUser(Map<String, dynamic> user) {
    currentUser = {
      ...?currentUser,
      ...user,
    };

    notifyListeners();
  }

  void setAuthenticated(bool value) {
    isAuthenticated = value;

    if (!value) {
      favoritesSetupCompleted = false;
      currentUser = null;
    }

    notifyListeners();
  }

  void setFavoritesSetupCompleted(bool value) {
    favoritesSetupCompleted = value;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } finally {
      isAuthenticated = false;
      favoritesSetupCompleted = false;
      currentUser = null;
      notifyListeners();
    }
  }
}

final authState = AuthState();
