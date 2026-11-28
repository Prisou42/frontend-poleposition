
import 'package:flutter/material.dart';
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

class _SprintQualifyingTabState
    extends State<SprintQualifyingTab> {

  final SprintQualifyingService service =
  SprintQualifyingService();

  String selectedSession = 'SQ3';

  List<dynamic> results = [];

  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadResults();
  }

  int get selectedIndex {
    switch (selectedSession) {
      case 'SQ1':
        return 0;
      case 'SQ2':
        return 1;
      case 'SQ3':
        return 2;
      default:
        return 2;
    }
  }


  Future<void> loadResults() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final data = await service.getResults(
        widget.season,
        widget.round,
        selectedSession,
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


  double? getSessionTime(dynamic driver) {
    final duration = driver['duration'];

    if (duration is! List ||
        selectedIndex >= duration.length) {
      return null;
    }

    final value = duration[selectedIndex];

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '');
  }

  double? getSessionGap(dynamic driver) {
    final gaps = driver['gap_to_leader'];

    if (gaps is! List || selectedIndex >= gaps.length) {
      return null;
    }

    final value = gaps[selectedIndex];

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '');
  }

  String formatTime(double? seconds) {
    if (seconds == null) return '-';

    final minutes = seconds ~/ 60;
    final remaining = seconds - minutes * 60;

    return '$minutes:${remaining.toStringAsFixed(3).padLeft(6, '0')}';
  }



  Widget buildFlag(String? flag) {
    if (flag == null || flag.isEmpty) {
      return const SizedBox(
        width: 30,
        height: 20,
      );
    }

    final url = flag.startsWith('http')
        ? flag
        : 'https://poleposition-api.onrender.com$flag';

    return Image.network(
      url,
      width: 30,
      height: 20,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return const SizedBox(
          width: 30,
          height: 20,
        );
      },
    );
  }

  Widget buildDriver(dynamic driver, int position) {
    final firstName = driver['first_name'] ?? '';
    final lastName = driver['last_name'] ?? '';

    final code = driver['code'] ?? '';

    final time = getSessionTime(driver);
    final gap = getSessionGap(driver);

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
                  code,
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
                formatTime(time),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),


            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // Garder uniquement les pilotes ayant un temps
    // dans la session sélectionnée.
    final sessionResults = results
        .where((driver) => getSessionTime(driver) != null)
        .toList();

    // Calculer le classement de la session
    // à partir des temps réalisés.
    sessionResults.sort((a, b) {
      return getSessionTime(a)!
          .compareTo(getSessionTime(b)!);
    });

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
              'SQ1',
              'SQ2',
              'SQ3',
            ].map((session) {
              return DropdownMenuItem<String>(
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

        else if (error != null)
          Expanded(
            child: Center(
              child: Text(error!),
            ),
          )

        else if (sessionResults.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'Aucun résultat disponible pour cette session.',
                ),
              ),
            )

          else
            Expanded(
              child: ListView.builder(
                itemCount: sessionResults.length,
                itemBuilder: (context, index) {
                  return buildDriver(
                    sessionResults[index],
                    index + 1,
                  );
                },
              ),
            ),
      ],
    );
  }
}

