
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:untitled/services/raceResults1Service.dart';
import 'package:untitled/widgets/race_results_widget.dart';
import 'package:untitled/widgets/sprintQualifyingTab.dart';
import 'package:untitled/widgets/sprintResultsTab.dart';

import '../models/raceDetails.dart';
import '../models/race_results.dart';
import '../services/raceDetailsService.dart';
import '../services/raceDetailsService.dart';
import '../widgets/polePositionAppBar.dart';

class RaceDetailsScreen extends StatefulWidget {
  final int season;
  final int round;

  const RaceDetailsScreen({
    super.key,
    required this.season,
    required this.round,
  });

  @override
  State<RaceDetailsScreen> createState() =>
      _RaceDetailsScreenState();
}

class _RaceDetailsScreenState extends State<RaceDetailsScreen> {
  final RaceDetailsService service = RaceDetailsService();
  final RaceResultsService resultsService = RaceResultsService();

  RaceDetails? race;

  List<RaceResult> results = [];

  bool isLoading = true;
  bool isResultsLoading = true;

  String? error;
  String? resultsError;

  @override
  void initState() {
    super.initState();
    loadRace();
  }

  Future<void> loadRace() async {
    setState(() {
      isLoading = true;
      isResultsLoading = true;
      error = null;
      resultsError = null;
    });

    try {
      final raceDetails = await service.getRaceDetails(
        widget.season,
        widget.round,
      );

      List<RaceResult> raceResults = [];
      String? raceResultsError;

      try {
        raceResults = await resultsService.getRaceResults(
          widget.season,
          widget.round,
        );
      } catch (e) {
        raceResultsError = e.toString();
      }

      if (!mounted) return;

      setState(() {
        race = raceDetails;
        results = raceResults;
        resultsError = raceResultsError;
        isLoading = false;
        isResultsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        isLoading = false;
        isResultsLoading = false;
      });
    }
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }


String formatTime(String? dateValue, String? timeValue) {
  if (dateValue == null ||
      timeValue == null ||
      dateValue.isEmpty ||
      timeValue.isEmpty ||
      dateValue == 'null' ||
      timeValue == 'null') {
    return 'Non programmée';
  }

  try {
    // La date et l'heure reçues de l'API sont en UTC.
    // On conserve la date telle qu'elle est fournie par la base.
    final date = dateValue.substring(0, 10);
    final dateParts = date.split('-');
    final timeParts = timeValue.split(':');

    final utcDateTime = DateTime.utc(
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      int.parse(dateParts[2]),
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );

    // Conversion vers l'heure locale du circuit.
    final circuitLocation =
        tz.getLocation(race!.circuitTimezone);

    final circuitTime =
        tz.TZDateTime.from(utcDateTime, circuitLocation);

    // Conversion vers l'heure du téléphone.
    final phoneTime = utcDateTime.toLocal();

    String formatDate(DateTime date) {
      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}';
    }

    String formatHour(DateTime date) {
      return '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    return 'Heure locale : ${formatDate(circuitTime)} à ${formatHour(circuitTime)}\n'
        'Mon heure : ${formatDate(phoneTime)} à ${formatHour(phoneTime)}';

  } catch (e) {
    return '$dateValue • $timeValue';
  }
}


  Widget buildSession(
      String title,
      String? date,
      String? time, {
        bool highlight = false,
      }) {
    if (date == null ||
        time == null ||
        date.isEmpty ||
        time.isEmpty ||
        date == 'null' ||
        time == 'null') {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      child: ListTile(
        leading: Icon(
          highlight ? Icons.flag : Icons.timer,
          color: highlight ? Colors.red : null,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
  padding: const EdgeInsets.only(top: 8),
  child: Text(
    formatTime(date, time),
    style: const TextStyle(
      fontSize: 13,
      height: 1.7,
      color: Colors.white70,
    ),
  ),
),
      ),
    );
  }

  Widget buildContent() {
    final currentRace = race!;

    return RefreshIndicator(
      onRefresh: loadRace,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GRAND PRIX N° ${currentRace.round}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  currentRace.raceName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Saison ${currentRace.season}'),
                const SizedBox(height: 5),
                Text(
                  'Fuseau horaire : ${currentRace.circuitTimezone}',
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            child: Text(
              'PROGRAMME DU WEEK-END',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          buildSession(
            'Essais libres 1',
            currentRace.fp1Date,
            currentRace.fp1Time,
          ),
          buildSession(
            'Essais libres 2',
            currentRace.fp2Date,
            currentRace.fp2Time,
          ),
          buildSession(
            'Essais libres 3',
            currentRace.fp3Date,
            currentRace.fp3Time,
          ),
          buildSession(
            'Qualifications sprint',
            currentRace.sprintQualifyingDate,
            currentRace.sprintQualifyingTime,
          ),
          buildSession(
            'Course sprint',
            currentRace.sprintDate,
            currentRace.sprintTime,
          ),
          buildSession(
            'Qualifications',
            currentRace.qualifyingDate,
            currentRace.qualifyingTime,
          ),
          buildSession(
            'COURSE',
            currentRace.raceDate,
            currentRace.raceTime,
            highlight: true,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildResultsTab() {
    if (isResultsLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (resultsError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              resultsError!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loadRace,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (results.isEmpty) {
      return const Center(
        child: Text('Résultats non disponibles'),
      );
    }

    return RefreshIndicator(
      onRefresh: loadRace,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'CLASSEMENT DE LA COURSE',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...results.map((result) {
            return ListTile(
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 25,
                    child: Text(
                      result.position?.toString() ?? '-',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  buildDriverFlag(result.flag),
                ],
              ),
              title: Text(

                ' ${result.firstName} ${result.lastName}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${result.code ?? ''} '
                    
                    ,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
              (result.gap != null &&
                  RegExp(r'^\+(\d+)\s*tours?$').hasMatch(result.gap!) &&
                  int.parse(
                    RegExp(r'^\+(\d+)').firstMatch(result.gap!)!.group(1)!,
                  ) > 7)
                ? 'Abandon'
                : result.gap ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),


                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override

  @override
  Widget build(BuildContext context) {
    final sprintWeekend = hasSprint;
    final tabs = <Tab>[
      const Tab(
        icon: Icon(Icons.calendar_month),
        text: 'Programme',
      ),
      const Tab(
        icon: Icon(Icons.emoji_events),
        text: 'Résultats',
      ),
      const Tab(
        icon: Icon(Icons.timer),
        text: 'Qualifs',
      ),
      if (sprintWeekend) ...[
        const Tab(
          icon: Icon(Icons.bolt),
          text: 'Sprint',
        ),
        const Tab(
          icon: Icon(Icons.timer_outlined),
          text: 'Qualifs Sprint',
        ),
      ],
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
  appBar: const PolePositionAppBar(
    title: 'Détails du Grand Prix',
  ),
        body: isLoading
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
                onPressed: loadRace,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        )
            : Column(
          children: [
            TabBar(
              isScrollable: true,
              tabs: [
                const Tab(text: 'Programme'),
                const Tab(text: 'Résultats'),
                const Tab(text: 'Qualifs'),

                if (sprintWeekend) ...[
                  const Tab(text: 'Sprint'),
                  const Tab(text: 'Qualifs Sprint'),
                ],
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  buildContent(),
                  buildResultsTab(),
                  buildQualifyingTab(),

                  if (sprintWeekend) ...[
                    SprintResultsTab(
                      season: widget.season,
                      round: widget.round,
                    ),
                    SprintQualifyingTab(
                      season: widget.season,
                      round: widget.round,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget buildQualifyingTab() {
    return RaceResultsWidget(
      season: widget.season,
      round: widget.round,
    );
  }

  bool get hasSprint {
    return race?.sprintDate != null &&
        race!.sprintDate!.isNotEmpty &&
        race!.sprintDate != 'null';
  }
  Widget buildDriverFlag(String? flag) {
    if (flag == null || flag.isEmpty) {
      return const SizedBox(
        width: 32,
        height: 22,
      );
    }

    final String flagUrl = flag.startsWith('http')
        ? flag
        : 'https://poleposition-api.onrender.com$flag';

    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Image.network(
        flagUrl,
        width: 32,
        height: 22,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.flag,
            size: 22,
          );
        },
      ),
    );
  }
}


