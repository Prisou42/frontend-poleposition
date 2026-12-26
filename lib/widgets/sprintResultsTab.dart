
import 'package:flutter/material.dart';
import '../services/sprintResultsService.dart';
import 'package:untitled/screens/driverScreenStat.dart';
class SprintResultsTab extends StatefulWidget {
  final int season;
  final int round;

  const SprintResultsTab({
    super.key,
    required this.season,
    required this.round,
  });

  @override
  State<SprintResultsTab> createState() =>
      _SprintResultsTabState();
}

class _SprintResultsTabState extends State<SprintResultsTab> {
  final SprintResultsService service = SprintResultsService();

  List<dynamic> results = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadResults();
  }

  Future<void> loadResults() async {
    try {
      final data = await service.getResults(
        widget.season,
        widget.round,
      );

      if (!mounted) return;

      setState(() {
        results = data;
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

  Widget buildFlag(String? flag) {
    if (flag == null || flag.isEmpty) {
      return const SizedBox(width: 28);
    }

    final url = flag.startsWith('http')
        ? flag
        : 'https://poleposition-api.onrender.com$flag';

    return Image.network(
      url,
      width: 28,
      height: 18,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
      const SizedBox(width: 28),
    );
  }

  Widget buildDriver(dynamic driver) {
  final position = driver['position']?.toString() ?? '-';

  final name =
      '${driver['first_name'] ?? ''} ${driver['last_name'] ?? ''}';

  final sprintTime = driver['sprint_time']?.toString() ?? '-';
  final status = driver['status']?.toString() ?? '';

  return InkWell(
    onTap: () {
      final driverId = int.tryParse(
        driver['driver_id']?.toString() ?? '',
      );

      if (driverId == null) {
        debugPrint('ID pilote introuvable : $name');
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DriverCareerScreen(
            driverId: driverId,
          ),
        ),
      );
    },

    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.withValues(alpha: 0.2),
          ),
        ),
      ),

      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  position,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              buildFlag(driver['flag']?.toString()),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      '${driver['constructor_name'] ?? ''}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    status == 'Finished' ? sprintTime : status,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 8),

              const Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null) {
      return Center(
        child: Text(error!),
      );
    }

    if (results.isEmpty) {
      return const Center(
        child: Text('Aucun résultat Sprint disponible.'),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        return buildDriver(results[index]);
      },
    );
  }
}
