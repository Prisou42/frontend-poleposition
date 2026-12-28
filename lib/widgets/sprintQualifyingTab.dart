
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/sprintQualifyingService.dart';

class SprintQualifyingTab extends StatefulWidget {
  final int season;
  final int round;

  const SprintQualifyingTab({
    super.key,
    required this.season,
    required this.round,
  });

  @override
  State<SprintQualifyingTab> createState() =>
      _SprintQualifyingTabState();
}

class _SprintQualifyingTabState extends State<SprintQualifyingTab> {
  final SprintQualifyingService service = SprintQualifyingService();

  String selectedSession = 'SQ3';

  List<Map<String, dynamic>> results = [];

  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadResults();
  }

  Future<void> loadResults() async {
    setState(() {
      isLoading = true;
      error = null;
      results = [];
    });

    try {
      final data = await service.getResults(
        widget.season,
        widget.round,
        selectedSession,
      );

      // Sécurisation du format des données
      final List<Map<String, dynamic>> parsedResults = [];

      // ignore: dead_code, unnecessary_type_check
      if (data is! List) {
          throw Exception(
    'getResults() doit renvoyer une List, '
    'mais renvoie ${data.runtimeType}',
  );
}

       for (final item in data) {
           if (item is Map) {
                parsedResults.add(
               Map<String, dynamic>.from(item),
    );
  }
}

      

      debugPrint('SESSION : $selectedSession');
      debugPrint('NOMBRE DE PILOTES : ${parsedResults.length}');

      for (final driver in parsedResults) {
        if (driver['last_name']
                ?.toString()
                .toLowerCase() ==
            'verstappen') {
          debugPrint('VERSTAPPEN SQ : $driver');
        }
      }

      if (!mounted) return;

      setState(() {
        results = parsedResults;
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

  void changeSession(String session) {
    if (selectedSession == session) return;

    setState(() {
      selectedSession = session;
    });

    loadResults();
  }

  double? getSessionTime(Map<String, dynamic> driver) {
    final value = driver['session_time'];

    if (value is num) return value.toDouble();

    return double.tryParse(value?.toString() ?? '');
  }

  double? getSessionGap(Map<String, dynamic> driver) {
    final value = driver['session_gap'];

    if (value is num) return value.toDouble();

    return double.tryParse(value?.toString() ?? '');
  }

  String formatTime(double? seconds) {
    if (seconds == null) return '-';

    final minutes = seconds ~/ 60;
    final remaining = seconds - minutes * 60;

    return '$minutes:${remaining.toStringAsFixed(3).padLeft(6, '0')}';
  }

  String formatGap(double? gap) {
    if (gap == null) return '-';

    if (gap == 0) return 'LEADER';

    return '+${gap.toStringAsFixed(3)}';
  }

  Widget buildFlag(String? flag) {
    final cleanFlag = flag?.trim() ?? '';

    if (cleanFlag.isEmpty) {
      return const SizedBox(
        width: 30,
        height: 20,
      );
    }

    final url = cleanFlag.startsWith('http')
        ? cleanFlag
        : 'https://poleposition-api.onrender.com$cleanFlag';

    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Image.network(
        url,
        width: 30,
        height: 20,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return const SizedBox(
            width: 30,
            height: 20,
            child: Icon(Icons.flag, size: 18),
          );
        },
      ),
    );
  }

  Widget buildSessionSelector() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: ['SQ1', 'SQ2', 'SQ3'].map((session) {
          final selected = selectedSession == session;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => changeSession(session),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: selected ? Colors.red : Colors.transparent,
                    border: Border.all(
                      color: selected ? Colors.red : Colors.grey,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    session,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : null,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildDriver(Map<String, dynamic> driver, int index) {
    final position =
        int.tryParse(driver['session_position']?.toString() ?? '') ??
        index + 1;

    final firstName = driver['first_name']?.toString() ?? '';
    final lastName = driver['last_name']?.toString() ?? '';
    final code = driver['code']?.toString() ?? '';
    final constructor = driver['constructor_name']?.toString() ?? '';

    final time = getSessionTime(driver);
    final gap = getSessionGap(driver);

    final displayValue = position == 1
        ? formatTime(time)
        : formatGap(gap);

    return InkWell(
      onTap: () {
        final driverId = int.tryParse(
          (driver['driver_id'] ?? driver['id'])?.toString() ?? '',
        );

        if (driverId == null) return;

        context.push('/drivers/$driverId/stats');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.withValues(alpha: 0.2),
            ),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$position',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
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
                    '$firstName $lastName',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    constructor.isEmpty
                        ? code
                        : '$code · $constructor',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Text(
              displayValue,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildSessionSelector(),

        Expanded(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              error!,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: loadResults,
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : results.isEmpty
                      ? Center(
                          child: Text(
                            'Résultats $selectedSession non disponibles',
                          ),
                        )
                      : ListView(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                selectedSession,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            ...results.asMap().entries.map((entry) {
                              return buildDriver(
                                entry.value,
                                entry.key,
                              );
                            }),
                          ],
                        ),
        ),
      ],
    );
  }
}
