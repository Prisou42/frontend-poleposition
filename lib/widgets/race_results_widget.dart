

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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
      final endpoint =
          '/races/${widget.season}/${widget.round}/qualifying/$selectedSession';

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

    return Image.network(
      url,
      width: 30,
      height: 20,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('ERREUR DRAPEAU : $url');
        debugPrint('DETAIL : $error');

        return const SizedBox(
          width: 30,
          height: 20,
          child: Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 18,
          ),
        );
      },
    );
  }

  Widget buildDriver(dynamic driver) {
    final position =
        driver['session_position']?.toString() ??
        driver['position']?.toString() ?? '-';

    final firstName = driver['given_name'] ?? '';
    final lastName = driver['family_name'] ?? '';
    final code = driver['driver_code'] ?? '';
    final constructor = driver['constructor_name'] ?? '';

    final time = driver[selectedSession.toLowerCase()] ?? '-';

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

    child: Container(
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
            time.toString(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    )
  )
    );
  }

  @override
  @override
Widget build(BuildContext context) {
  return Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: InkWell(
          onTap: () {
            if (results.isEmpty) return;

            final driverId = int.tryParse(
              results.first['driver_id']?.toString() ?? '',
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
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Statistiques des pilotes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 18),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
}
