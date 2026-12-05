
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/polePositionAppBar.dart';
import '../services/driverService.dart';
import '../services/teamService.dart';
import '../services/favoritesService.dart' ;
import '../services/authState.dart';

class FavoritesSetupScreen extends StatefulWidget {
  const FavoritesSetupScreen({super.key});

  @override
  State<FavoritesSetupScreen> createState() =>
      _FavoritesSetupScreenState();
}

class _FavoritesSetupScreenState
    extends State<FavoritesSetupScreen> {

  final FavoritesService _favoritesService = FavoritesService();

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
      debugPrint('PREMIER PILOTE : ${results[0].isNotEmpty ? results[0].first : "Aucun"}');
      debugPrint('PREMIERE ECURIE : ${results[1].isNotEmpty ? results[1].first : "Aucune"}');
      debugPrint('NOMBRE DE PILOTES : ${results[0].length}');
      debugPrint('NOMBRE D\'ECURIES : ${results[1].length}');

      if (results[1].isNotEmpty) {
          debugPrint('PREMIERE ECURIE : ${results[1].first}');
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

  Widget buildDriverCard(Map<String, dynamic> driver) {
    final int id = int.parse(driver['id'].toString());
    final bool selected = selectedDrivers.contains(id);

    final String name =
        '${driver['first_name'] ?? ''} ${driver['last_name'] ?? ''}';

    return CheckboxListTile(
      value: selected,
      onChanged: isSaving ? null : (_) => toggleDriver(id),
      title: Text(name.trim()),
      subtitle: Text(driver['nationality'] ?? ''),
      secondary: CircleAvatar(
        child: Text(
          driver['code']?.toString() ?? '?',
        ),
      ),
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

    final String? logo = team['logo']?.toString();

    return CheckboxListTile(
      value: selected,
      onChanged: isSaving ? null : (_) => toggleTeam(id),
      title: Text(team['name'] ?? 'Écurie'),
      subtitle: Text(team['nationality'] ?? ''),
      secondary: logo != null && logo.isNotEmpty
          ? Image.network(
        logo,
        width: 45,
        height: 45,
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
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null && drivers.isEmpty && teams.isEmpty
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton(
                    onPressed: isSaving ? null : finishSetup,
                    child: isSaving
                        ? const CircularProgressIndicator()
                        : const Text(
                      'Valider mes favoris',
                    ),
                  ),

                  TextButton(
                    onPressed: isSaving ? null : skipSetup,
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
