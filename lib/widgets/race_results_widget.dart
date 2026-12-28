
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:untitled/config/APIConfig.dart';
import 'package:untitled/services/api_service.dart';
import 'package:untitled/screens/driverScreenStat.dart';

class RaceResultsWidget extends StatefulWidget {
  final int season;
  final int round;

  const RaceResultsWidget({
    super.key,
    required this.season,
    required this.round,
  });

  @override
  State<RaceResultsWidget> createState() =>
      _RaceResultsWidgetState();
}

class _RaceResultsWidgetState extends State<RaceResultsWidget> {
  String selectedSession = 'Q3';

  List<dynamic> results = [];

  bool isLoading = false;
  String? errorMessage;

  final String baseUrl = ApiConfig.baseUrl;

  @override
  void initState() {
    super.initState();
    loadResults();
  }

  Future<void> loadResults() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
      results = [];
    });

    try {
      final endpoint =
          '/races/${widget.season}/${widget.round}/qualifying/$selectedSession';

      final response = await ApiService.get(
        Uri.parse('$baseUrl$endpoint'),
      );

      ApiService.checkResponse(
        response      );

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        throw const FormatException(
          'Le format des résultats reçus est incorrect.',
        );
      }

      final rawResults = data['results'];

      if (rawResults is! List) {
        throw const FormatException(
          'Les résultats des qualifications sont indisponibles.',
        );
      }

      if (!mounted) return;

      setState(() {
        results = rawResults;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      debugPrint('QUALIFYING ERROR: $e');

      if (!mounted) return;

      setState(() {
        errorMessage = ApiService.userMessage(e);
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
        : '$baseUrl$cleanFlag';

    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Image.network(
        url,
        width: 30,
        height: 20,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const SizedBox(
            width: 30,
            height: 20,
            child: Icon(Icons.flag, size: 18),
          );
        },
      ),
    );
  }

  Widget buildDriver(dynamic driver) {
    final position =
        driver['session_position']?.toString() ??
        driver['position']?.toString() ??
        '-';

    final firstName = driver['given_name']?.toString() ?? '';
    final lastName = driver['family_name']?.toString() ?? '';
    final code = driver['driver_code']?.toString() ?? '';
    final constructor =
        driver['constructor_name']?.toString() ?? '';

    final time =
        driver[selectedSession.toLowerCase()]?.toString() ?? '-';

    final flag = driver['flag']?.toString();

    return InkWell(
      onTap: () {
        final driverId = int.tryParse(
          driver['driver_id']?.toString() ?? '',
        );

        if (driverId == null) return;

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
                position,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            buildFlag(flag),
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
                    '$code · $constructor',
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
              time,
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

  Widget buildSessionSelector() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: ['Q1', 'Q2', 'Q3'].map((session) {
          final selected = selectedSession == session;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => changeSession(session),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.red
                        : Colors.transparent,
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

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          buildSessionSelector(),
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : errorMessage != null
                    ? Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.wifi_off,
                                size: 42,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                errorMessage!,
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
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: results.length + 1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    selectedSession,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              }

                              return buildDriver(
                                results[index - 1],
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
