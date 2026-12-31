

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/driverStanding.dart';
import '../services/standinsService.dart';
import '../widgets/polePositionAppBar.dart';

class DriversStandingsScreen extends StatefulWidget {
  const DriversStandingsScreen({super.key});

  @override
  State<DriversStandingsScreen> createState() =>
      _DriversStandingsScreenState();
}

class _DriversStandingsScreenState
    extends State<DriversStandingsScreen> {
  final StandingsService service = StandingsService();

  List<DriverStanding> drivers = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadStandings();
  }

  Future<void> loadStandings() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final result = await service.getDriversStandings();

      if (!mounted) return;

      setState(() {
        drivers = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  String formatPoints(double points) {
    return points % 1 == 0
        ? points.toStringAsFixed(0)
        : points.toStringAsFixed(2);
  }

  Widget buildDriver(DriverStanding driver) {
    final flag = StandingsService.imageUrl(driver.flag);
    debugPrint('PILOTE : ${driver.fullName}');
    debugPrint('FLAG : ${driver.flag} | URL : $flag');

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      child: ListTile(
        onTap: () {
          context.push('/drivers/${driver.id}/stats');
        },
        leading: SizedBox(
          width: 62,
          child: Row(
            children: [
              SizedBox(
                width: 15,
                child: Text(
                  '${driver.position}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: flag.isEmpty
                    ? const Icon(Icons.flag)
                    : Image.network(
  flag,
  width: 30,
  height: 20,
  fit: BoxFit.contain,
  loadingBuilder: (context, child, loadingProgress) {
    if (loadingProgress == null) return child;

    return const SizedBox(
      width: 30,
      height: 20,
      child: Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  },
  errorBuilder: (context, error, stackTrace) {
    debugPrint('ERREUR CHARGEMENT IMAGE : $flag');
    debugPrint('DÉTAIL ERREUR : $error');

    return const Icon(Icons.flag);
  },
),
              ),
            ],
          ),
        ),
        title: Text(
          driver.fullName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          driver.constructorName,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              formatPoints(driver.points),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'PTS',
              style: TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PolePositionAppBar(
        title: 'Classement pilotes',
      ),
      body: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
          ),
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              error!,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: loadStandings,
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadStandings,
                        child: ListView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          children: [
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'PILOTES',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            if (drivers.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: Text(
                                    'Aucun classement disponible.',
                                  ),
                                ),
                              ),
                            ...drivers.map(buildDriver),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
