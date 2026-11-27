
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/APIConfig.dart';
import '../services/favoritesService.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage>
    with SingleTickerProviderStateMixin {
  final FavoritesService _favoritesService = FavoritesService();

  List<Map<String, dynamic>> _drivers = [];
  List<Map<String, dynamic>> _teams = [];

  bool _loading = true;
  bool _removing = false;
  String? _error;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);
    _loadFavorites();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Construire une URL complète pour les images
  String _imageUrl(String? path) {
    if (path == null || path.isEmpty) return '';

    final uri = Uri.parse(path);

    if (uri.hasScheme) {
      return path;
    }

    return Uri.parse(ApiConfig.baseUrl).resolve(path).toString();
  }

  // Récupérer les favoris depuis l'API
  Future<void> _loadFavorites({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final data = await _favoritesService.getFavorites();

      if (data['success'] != true) {
        throw Exception('Réponse API invalide.');
      }

      final drivers = List<Map<String, dynamic>>.from(
        (data['drivers'] as List? ?? []).map(
              (item) => Map<String, dynamic>.from(item),
        ),
      );

      final teams = List<Map<String, dynamic>>.from(
        (data['teams'] as List? ?? []).map(
              (item) => Map<String, dynamic>.from(item),
        ),
      );

      if (!mounted) return;

      setState(() {
        _drivers = drivers;
        _teams = teams;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  // Vérifier si un pilote est déjà en favori
  bool _isDriverFavorite(int id) {
    return _drivers.any(
          (driver) => int.tryParse('${driver['id']}') == id,
    );
  }

  // Vérifier si une écurie est déjà en favori
  bool _isTeamFavorite(int id) {
    return _teams.any(
          (team) => int.tryParse('${team['id']}') == id,
    );
  }

  // Ajouter un pilote
  Future<void> _addDriver(
      int id,
      StateSetter updateDialog,
      ) async {
    updateDialog(() {
      _addingId = id;
    });

    try {
      await _favoritesService.addDriver(id);

      await _loadFavorites(showLoader: false);

      if (!mounted) return;

      updateDialog(() {
        _addingId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilote ajouté aux favoris.'),
        ),
      );
    } catch (e) {
      updateDialog(() {
        _addingId = null;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  // Ajouter une écurie
  Future<void> _addTeam(
      int id,
      StateSetter updateDialog,
      ) async {
    updateDialog(() {
      _addingId = id;
    });

    try {
      await _favoritesService.addTeam(id);

      await _loadFavorites(showLoader: false);

      if (!mounted) return;

      updateDialog(() {
        _addingId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Écurie ajoutée aux favoris.'),
        ),
      );
    } catch (e) {
      updateDialog(() {
        _addingId = null;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  int? _addingId;

  // Ouvrir la fenêtre d'ajout selon l'onglet sélectionné
  Future<void> _openAddDialog() async {
    final bool isDriver = _tabController.index == 0;

    final Future<List<Map<String, dynamic>>> catalogFuture =
    isDriver
        ? _favoritesService.getAllDrivers()
        : _favoritesService.getAllTeams();

    final searchController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        isDriver
                            ? 'Ajouter un pilote'
                            : 'Ajouter une écurie',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: isDriver
                              ? 'Rechercher un pilote...'
                              : 'Rechercher une écurie...',
                          prefixIcon: const Icon(Icons.search),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (_) {
                          updateDialog(() {});
                        },
                      ),
                    ),

                    const SizedBox(height: 12),

                    Expanded(
                      child: FutureBuilder<
                          List<Map<String, dynamic>>>(
                        future: catalogFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (snapshot.hasError) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  'Impossible de charger la liste : '
                                      '${snapshot.error}',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }

                          final catalog = snapshot.data ?? [];

                          final query = searchController.text
                              .trim()
                              .toLowerCase();

                          final filtered = catalog.where((item) {
                            final name = isDriver
                                ? '${item['first_name'] ?? ''} '
                                '${item['last_name'] ?? ''}'
                                : '${item['name'] ?? ''}';

                            return name.toLowerCase().contains(query);
                          }).toList();

                          if (filtered.isEmpty) {
                            return const Center(
                              child: Text('Aucun résultat.'),
                            );
                          }

                          return ListView.builder(
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final item = filtered[index];

                              final id = int.tryParse(
                                '${item['id']}',
                              );

                              if (id == null) {
                                return const SizedBox.shrink();
                              }

                              final alreadyFavorite = isDriver
                                  ? _isDriverFavorite(id)
                                  : _isTeamFavorite(id);

                              final isAdding = _addingId == id;

                              final name = isDriver
                                  ? '${item['first_name'] ?? ''} '
                                  '${item['last_name'] ?? ''}'
                                  : '${item['name'] ?? 'Écurie inconnue'}';

                              final imagePath = isDriver
                                  ? (item['image_url'] ??
                                  item['photo_url'])
                                  : (item['logo'] ??
                                  item['imageurl']);

                              return ListTile(
                                leading: SizedBox(
                                  width: 55,
                                  height: 50,
                                  child: _networkImage(
                                    imagePath?.toString(),
                                    width: 55,
                                    height: 50,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                title: Text(
                                  name.trim(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                trailing: alreadyFavorite
                                    ? const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                )
                                    : isAdding
                                    ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child:
                                  CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                    : IconButton(
                                  icon: const Icon(
                                    Icons.star_border,
                                  ),
                                  tooltip: 'Ajouter aux favoris',
                                  onPressed: _addingId != null
                                      ? null
                                      : () {
                                    if (isDriver) {
                                      _addDriver(
                                        id,
                                        updateDialog,
                                      );
                                    } else {
                                      _addTeam(
                                        id,
                                        updateDialog,
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    searchController.dispose();
  }

  // Supprimer un pilote des favoris
  Future<void> _removeDriver(
      Map<String, dynamic> driver,
      ) async {
    final id = int.tryParse('${driver['id']}');

    if (id == null || _removing) return;

    setState(() => _removing = true);

    try {
      await _favoritesService.removeDriver(id);

      await _loadFavorites(showLoader: false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilote retiré des favoris.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _removing = false);
      }
    }
  }

  // Supprimer une écurie des favoris
  Future<void> _removeTeam(
      Map<String, dynamic> team,
      ) async {
    final id = int.tryParse('${team['id']}');

    if (id == null || _removing) return;

    setState(() => _removing = true);

    try {
      await _favoritesService.removeTeam(id);

      await _loadFavorites(showLoader: false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Écurie retirée des favoris.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _removing = false);
      }
    }
  }

  // Image avec gestion des erreurs
  Widget _networkImage(
      String? path, {
        double width = 65,
        double height = 65,
        BoxFit fit = BoxFit.contain,
      }) {
    final url = _imageUrl(path);

    if (url.isEmpty) {
      return const Icon(
        Icons.image_not_supported,
        size: 35,
      );
    }

    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
          Icons.image_not_supported,
          size: 35,
          color: Colors.grey,
        );
      },
    );
  }

  // Carte d'un pilote
  Widget _driverCard(Map<String, dynamic> driver) {
    final firstName = driver['first_name'] ?? '';
    final lastName = driver['last_name'] ?? '';
    final name = '$firstName $lastName'.trim();

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        onTap: () {
          final int? driverId = int.tryParse(
            driver['id'].toString(),
          );

          if (driverId != null) {
            context.push('/drivers/$driverId/stats');
          }
        },
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _networkImage(
            driver['image_url']?.toString(),
            width: 65,
            height: 65,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Row(
          children: [
            if (driver['flag'] != null)
              Image.network(
                _imageUrl(driver['flag'].toString()),
                width: 24,
                height: 16,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox.shrink();
                },
              ),
            const SizedBox(width: 8),
            const Text('Pilote'),
          ],
        ),
        trailing: IconButton(
          onPressed: _removing
              ? null
              : () => _removeDriver(driver),
          icon: const Icon(
            Icons.star,
            color: Colors.amber,
          ),
          tooltip: 'Retirer des favoris',
        ),
      ),
    );
  }

  // Carte d'une écurie
  Widget _teamCard(Map<String, dynamic> team) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        onTap: () {
          final int? teamId = int.tryParse(
            team['id'].toString(),
          );

          if (teamId != null) {
            context.push('/teams/$teamId/historic-stats');
          }
        },
        leading: _networkImage(
          team['logo']?.toString(),
          width: 75,
          height: 55,
          fit: BoxFit.contain,
        ),
        title: Text(
          team['name']?.toString() ?? 'Écurie inconnue',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: const Text('Écurie'),
        trailing: IconButton(
          onPressed: _removing
              ? null
              : () => _removeTeam(team),
          icon: const Icon(
            Icons.star,
            color: Colors.amber,
          ),
          tooltip: 'Retirer des favoris',
        ),
      ),
    );
  }

  // Liste des pilotes
  Widget _buildDrivers() {
    if (_drivers.isEmpty) {
      return _emptyState(
        'Aucun pilote en favori',
        'Ajoute tes pilotes préférés pour les retrouver ici.',
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _drivers.length,
      itemBuilder: (context, index) {
        return _driverCard(_drivers[index]);
      },
    );
  }

  // Liste des écuries
  Widget _buildTeams() {
    if (_teams.isEmpty) {
      return _emptyState(
        'Aucune écurie en favori',
        'Ajoute tes écuries préférées pour les retrouver ici.',
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _teams.length,
      itemBuilder: (context, index) {
        return _teamCard(_teams[index]);
      },
    );
  }

  // Affichage lorsqu'il n'y a aucun favori
  Widget _emptyState(
      String title,
      String description,
      ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 100),
        const Icon(
          Icons.star_border,
          size: 65,
          color: Colors.grey,
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go('/');
          },
        ),
        title: const Text('Mes favoris'),
        actions: [
          IconButton(
            onPressed: _openAddDialog,
            icon: const Icon(Icons.add),
            tooltip: 'Ajouter un favori',
          ),
          IconButton(
            onPressed: () => _loadFavorites(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Pilotes (${_drivers.length})'),
            Tab(text: 'Écuries (${_teams.length})'),
          ],
        ),
      ),
      body: _loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : _error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 45,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _loadFavorites(),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      )
          : TabBarView(
        controller: _tabController,
        children: [
          RefreshIndicator(
            onRefresh: () =>
                _loadFavorites(showLoader: false),
            child: _buildDrivers(),
          ),
          RefreshIndicator(
            onRefresh: () =>
                _loadFavorites(showLoader: false),
            child: _buildTeams(),
          ),
        ],
      ),
    );
  }
}
