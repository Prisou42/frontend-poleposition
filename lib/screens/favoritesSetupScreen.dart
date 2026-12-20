
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:untitled/config/APIConfig.dart';

import '../widgets/polePositionAppBar.dart';
import '../services/driverService.dart';
import '../services/teamService.dart';
import '../services/favoritesService.dart';
import '../services/authState.dart';

class FavoritesSetupScreen extends StatefulWidget {
  const FavoritesSetupScreen({super.key});

  @override
  State<FavoritesSetupScreen> createState() =>
      _FavoritesSetupScreenState();
}

class _FavoritesSetupScreenState
    extends State<FavoritesSetupScreen> {
  final FavoritesService _favoritesService =
      FavoritesService();

  List<Map<String, dynamic>> drivers = [];
  List<Map<String, dynamic>> teams = [];

  final Set<int> selectedDrivers = {};
  final Set<int> selectedTeams = {};

  bool isLoading = true;
  bool isSaving = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final results = await Future.wait([
        DriverService.getDrivers(),
        TeamService.getTeams(),
      ]);

      debugPrint(
        'PREMIER PILOTE : '
        '${results[0].isNotEmpty ? results[0].first : "Aucun"}',
      );

      debugPrint(
        'PREMIERE ECURIE : '
        '${results[1].isNotEmpty ? results[1].first : "Aucune"}',
      );

      debugPrint('NOMBRE DE PILOTES : ${results[0].length}');
      debugPrint('NOMBRE D\'ECURIES : ${results[1].length}');

      if (results[0].isNotEmpty) {
        debugPrint(
          'PREMIER DRAPEAU : ${results[0].first['flag']}',
        );
      }

      if (!mounted) return;

      setState(() {
        drivers = results[0];
        teams = results[1];
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });
    }
  }

  String getFlagUrl(dynamic flagPath) {
    if (flagPath == null ||
        flagPath.toString().trim().isEmpty) {
      return '';
    }

    final path = flagPath.toString().trim();

    if (path.startsWith('http://') ||
        path.startsWith('https://')) {
      return path;
    }

    final baseUrl = ApiConfig.baseUrl.endsWith('/')
        ? ApiConfig.baseUrl.substring(
            0,
            ApiConfig.baseUrl.length - 1,
          )
        : ApiConfig.baseUrl;

    final normalizedPath = path.startsWith('/')
        ? path.substring(1)
        : path;

    return '$baseUrl/$normalizedPath';
  }

  void toggleDriver(int id) {
    setState(() {
      if (selectedDrivers.contains(id)) {
        selectedDrivers.remove(id);
      } else {
        selectedDrivers.add(id);
      }
    });
  }

  void toggleTeam(int id) {
    setState(() {
      if (selectedTeams.contains(id)) {
        selectedTeams.remove(id);
      } else {
        selectedTeams.add(id);
      }
    });
  }

  Future<void> finishSetup() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
      errorMessage = null;
    });

    try {
      for (final id in selectedDrivers) {
        await _favoritesService.addDriver(id);
      }

      for (final id in selectedTeams) {
        await _favoritesService.addTeam(id);
      }

      await _favoritesService.completeSetup();

      authState.setFavoritesSetupCompleted(true);

      if (!mounted) return;

      context.go('/');
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
        isSaving = false;
      });
    }
  }
  String _teamFlagUrl(dynamic nationality) {
  final country = nationality?.toString().trim().toLowerCase() ?? '';

  const flags = {
    'german': 'de',
    'germany': 'de',
    'italian': 'it',
    'italy': 'it',
    'austrian': 'at',
    'austria': 'at',
    'british': 'gb',
    'united kingdom': 'gb',
    'french': 'fr',
    'france': 'fr',
    'american': 'us',
    'united states': 'us',
  };

  final code = flags[country];

  if (code == null) return '';

  return '/flags1/$code.webp';
}

  Widget buildDriverFlag(Map<String, dynamic> driver) {
    final flagUrl = getFlagUrl(driver['flag']);

    return Container(
      width: 48,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(5),
      ),
      clipBehavior: Clip.antiAlias,
      child: flagUrl.isNotEmpty
          ? Image.network(
              flagUrl,
              width: 48,
              height: 34,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) {
                debugPrint(
                  'ERREUR DRAPEAU FAVORI : $flagUrl',
                );

                return const Icon(Icons.flag, size: 25);
              },
            )
          : const Icon(
              Icons.flag,
              size: 25,
            ),
    );
  }

  Widget buildDriverCard(Map<String, dynamic> driver) {
    final int? id = int.tryParse(
      driver['id']?.toString() ?? '',
    );

    if (id == null) {
      debugPrint('IDENTIFIANT PILOTE MANQUANT : $driver');
      return const SizedBox.shrink();
    }

    final bool selected = selectedDrivers.contains(id);

    final String name =
        '${driver['first_name'] ?? ''} '
        '${driver['last_name'] ?? ''}'.trim();

    return CheckboxListTile(
      value: selected,
      onChanged: isSaving
          ? null
          : (_) => toggleDriver(id),
      title: Text(name),
      subtitle: Text(
        driver['nationality']?.toString() ?? '',
      ),
      secondary: buildDriverFlag(driver),
    );
  }
  

  Widget buildTeamCard(Map<String, dynamic> team) {
    final int? id = int.tryParse(
      (team['id'] ?? team['teamid'])?.toString() ?? '',
    );

    if (id == null) {
      debugPrint('IDENTIFIANT ECURIE MANQUANT : $team');
      return const SizedBox.shrink();
    }

    final bool selected = selectedTeams.contains(id);

    final flagUrl = getFlagUrl(
  _teamFlagUrl(team['nationality']),
);

    return CheckboxListTile(
      value: selected,
      onChanged: isSaving
          ? null
          : (_) => toggleTeam(id),
      title: Text(
        team['name']?.toString() ?? 'Écurie',
      ),
      subtitle: Text(
        team['nationality']?.toString() ?? '',
      ),
      secondary: flagUrl.isNotEmpty
    ? Image.network(
        flagUrl,
        width: 45,
        height: 30,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.flag),
      )
    : const Icon(Icons.flag),
    );
  }

  Future<void> skipSetup() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
      errorMessage = null;
    });

    try {
      await _favoritesService.completeSetup();

      authState.setFavoritesSetupCompleted(true);

      if (!mounted) return;

      context.go('/');
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
        isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const PolePositionDrawer(),

      appBar: AppBar(
        title: const Text('Personnalise PolePosition'),
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : errorMessage != null &&
                  drivers.isEmpty &&
                  teams.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(errorMessage!),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: loadData,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const Text(
                            'Choisis tes favoris',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Sélectionne tes pilotes et tes écuries préférés '
                            'pour personnaliser ton expérience.',
                          ),

                          const SizedBox(height: 25),

                          Text(
                            'PILOTES (${selectedDrivers.length})',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          ...drivers.map(buildDriverCard),

                          const SizedBox(height: 25),

                          Text(
                            'ÉCURIES (${selectedTeams.length})',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          ...teams.map(buildTeamCard),

                          if (errorMessage != null) ...[
                            const SizedBox(height: 15),
                            Text(
                              errorMessage!,
                              style: const TextStyle(
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                          children: [
                            ElevatedButton(
                              onPressed:
                                  isSaving ? null : finishSetup,
                              child: isSaving
                                  ? const CircularProgressIndicator()
                                  : const Text(
                                      'Valider mes favoris',
                                    ),
                            ),

                            TextButton(
                              onPressed:
                                  isSaving ? null : skipSetup,
                              child: const Text('Plus tard'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
