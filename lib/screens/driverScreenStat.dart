
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:untitled/config/APIConfig.dart';

import '../widgets/polePositionAppBar.dart';

class DriverCareerScreen extends StatefulWidget {
  final int driverId;

  const DriverCareerScreen({
    super.key,
    required this.driverId,
  });

  @override
  State<DriverCareerScreen> createState() =>
      _DriverCareerScreenState();
}

class _DriverCareerScreenState
    extends State<DriverCareerScreen> {
  Map<String, dynamic>? driver;

  bool isLoading = true;
  String? error;

  final String baseUrl = ApiConfig.baseUrl;

  @override
  void initState() {
    super.initState();
    fetchCareerStats();
  }

  Future<void> fetchCareerStats() async {
    final url =
        '$baseUrl/drivers/${widget.driverId}/career-stats';

    debugPrint('URL appelée : $url');

    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 20));

      debugPrint('STATUS STATS : ${response.statusCode}');
      debugPrint('BODY STATS : ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (!mounted) return;

        setState(() {
          driver = Map<String, dynamic>.from(data);
          isLoading = false;
          error = null;
        });

        debugPrint('DRAPEAU PILOTE : ${driver?['flag']}');
      } else {
        if (!mounted) return;

        setState(() {
          error =
              'Erreur HTTP ${response.statusCode} : ${response.body}';
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('ERREUR STATS : $e');

      if (!mounted) return;

      setState(() {
        error = 'Erreur : $e';
        isLoading = false;
      });
    }
  }

  Widget statCard(String title, dynamic value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value?.toString() ?? '0',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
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

    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;

    final normalizedPath = path.startsWith('/')
        ? path.substring(1)
        : path;

    return '$normalizedBase/$normalizedPath';
  }

  Widget buildDriverFlag(String flagUrl) {
    return Container(
      width: 110,
      height: 75,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: flagUrl.isNotEmpty
          ? Image.network(
              flagUrl,
              width: 110,
              height: 75,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) {
                debugPrint('ERREUR DRAPEAU : $flagUrl');

                return const Icon(
                  Icons.flag,
                  size: 45,
                );
              },
            )
          : const Icon(
              Icons.flag,
              size: 45,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final flagUrl = driver == null
        ? ''
        : getFlagUrl(driver!['flag']);

    return Scaffold(
      drawer: const PolePositionDrawer(),
      appBar: const PolePositionAppBar(
        title: 'STATISTIQUES DE CARRIÈRE',
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                              error = null;
                            });

                            fetchCareerStats();
                          },
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              : driver == null
                  ? const Center(
                      child: Text('Pilote introuvable.'),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Column(
                              children: [
                                buildDriverFlag(flagUrl),

                                const SizedBox(height: 12),

                                Text(
                                  '${driver!['first_name'] ?? ''} '
                                  '${driver!['last_name'] ?? ''}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  driver!['nationality']?.toString() ?? '',
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          const Text(
                            'BILAN DE CARRIÈRE',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            childAspectRatio: 1.5,
                            children: [
                              statCard(
                                'Grands Prix',
                                driver!['total_races'],
                              ),
                              statCard(
                                'Victoires',
                                driver!['wins'],
                              ),
                              statCard(
                                'Podiums',
                                driver!['podiums'],
                              ),
                              statCard(
                                'Pole positions',
                                driver!['poles'],
                              ),
                              statCard(
                                'Meilleurs tours',
                                driver!['fastest_laps'],
                              ),
                              statCard(
                                'Points',
                                driver!['points'],
                              ),
                              statCard(
                                'Titres mondiaux',
                                driver!['championships'],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
    );
  }
}
