

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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

  final String baseUrl =
      'https://poleposition-api.onrender.com';

  @override
  void initState() {
    super.initState();
    loadResults();
  }

  Future<void> loadResults() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final isRace = selectedSession == 'Race Results';

      final endpoint = isRace
          ? '/races/${widget.season}/${widget.round}/results'
          : '/races/${widget.season}/${widget.round}/qualifying/$selectedSession';

      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur HTTP ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        throw Exception('Format JSON invalide');
      }

      final rawResults = data['results'];

      if (rawResults is! List) {
        throw Exception('Aucun champ results trouvé dans la réponse API');
      }

      if (!mounted) return;

      setState(() {
        results = rawResults;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Widget buildFlag(String? flag) {
    if (flag == null || flag.isEmpty) {
      return const SizedBox(
        width: 30,
        height: 20,
      );
    }

    return Image.network(
      flag.startsWith('http')
          ? flag
          : '$baseUrl$flag',
      width: 30,
      height: 20,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return const SizedBox(
          width: 30,
          height: 20,
        );
      },
    );
  }

  Widget buildDriver(dynamic driver) {
    final isRace = selectedSession == 'Race Results';

    final position = isRace
        ? driver['position']?.toString() ?? '-'
        : driver['session_position']?.toString() ??
        driver['position']?.toString() ?? '-';

    final firstName = isRace
        ? driver['given_name'] ?? driver['first_name'] ?? ''
        : driver['given_name'] ?? '';

    final lastName = isRace
        ? driver['family_name'] ?? driver['last_name'] ?? ''
        : driver['family_name'] ?? '';

    final code = isRace
        ? driver['code'] ?? driver['driver_code'] ?? ''
        : driver['driver_code'] ?? '';

    final constructor = driver['constructor_name'] ?? '';

    final time = isRace
        ? driver['time'] ?? driver['gap'] ?? '-'
        : driver[selectedSession.toLowerCase()] ?? '-';

    final flag = driver['flag']?.toString();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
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
            time?.toString() ?? '-',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: DropdownButtonFormField<String>(
            value: selectedSession,
            decoration: const InputDecoration(
              labelText: 'Session',
              border: OutlineInputBorder(),
            ),
            items: [
              'Q1',
              'Q2',
              'Q3',

            ].map((session) {
              return DropdownMenuItem(
                value: session,
                child: Text(session),
              );
            }).toList(),

            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedSession = value;
              });

              loadResults();
            },
          ),
        ),

        if (isLoading)
          const Expanded(
            child: Center(
              child: CircularProgressIndicator(),
            ),
          )

        else if (errorMessage != null)
          Expanded(
            child: Center(
              child: Text(errorMessage!),
            ),
          )

        else if (results.isEmpty)
            const Expanded(
              child: Center(
                child: Text('Aucun résultat disponible'),
              ),
            )

          else
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  return buildDriver(results[index]);
                },
              ),
            ),
      ],
    );
  }
}
