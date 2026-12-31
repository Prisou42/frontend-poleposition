
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/pole_position_drawer.dart';
import 'package:untitled/models/races.dart';
import 'package:untitled/services/raceService.dart';
import '../widgets/polePositionAppBar.dart';

class RacesScreen extends StatefulWidget {
  const RacesScreen({super.key});

  @override
  State<RacesScreen> createState() => _RacesScreenState();
}

class _RacesScreenState extends State<RacesScreen> {
  final RacesService service = RacesService();

  List<Race> races = [];

  bool isLoading = true;
  String? error;

  int selectedSeason = 2026;

  final List<int> availableSeasons = [2026, 2027];

  @override
  void initState() {
    super.initState();
    loadRaces();
  }

  Future<void> loadRaces() async {
    final seasonToLoad = selectedSeason;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
         final result = await service.getRaces(
               season: seasonToLoad,
);
      if (!mounted || selectedSeason != seasonToLoad) return;

      setState(() {
        races = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted || selectedSeason != seasonToLoad) return;

      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> changeSeason(int season) async {
    if (season == selectedSeason) return;

    setState(() {
      selectedSeason = season;
      races = [];
    });

    await loadRaces();
  }

  Future<void> openSource(String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return;
    }

    try {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('Impossible d’ouvrir la source : $e');
    }
  }

  Widget buildRace(Race race) {
    final imageUrl = RacesService.imageUrl(race.circuitImage);
    debugPrint('COURSE : ${race.raceName}');
    debugPrint(
  'IMAGE : ${race.circuitImage} | URL : $imageUrl',
);

    final source = race.circuitImageSource.trim();
    final sourceUrl = race.circuitImageSourceUrl.trim();

    final hasSource = source.isNotEmpty;

    final uri = Uri.tryParse(sourceUrl);
    final hasValidSourceUrl = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http');

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.push('/races/${race.season}/${race.round}');
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl.isNotEmpty)
              SizedBox(
                height: 155,
                width: double.infinity,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  },
                  errorBuilder: (_, __, ___) {
                    return const Center(
                      child: Icon(Icons.flag, size: 45),
                    );
                  },
                ),
              ),

            if (hasSource)
              Padding(
                padding: const EdgeInsets.only(
                  left: 14,
                  right: 14,
                  top: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.photo_camera_outlined,
                      size: 13,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Source : ',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                    ),
                    Flexible(
                      child: hasValidSourceUrl
                          ? GestureDetector(
                              onTap: () => openSource(sourceUrl),
                              child: Text(
                                source,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            )
                          : Text(
                              source,
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${race.round}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          race.raceName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${race.formattedDate} • ${race.formattedPhoneTime}',
                          style: TextStyle(
                            color: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSeasonSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      child: Row(
        children: [
          
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: selectedSeason,
                borderRadius: BorderRadius.circular(10),
                items: availableSeasons.map((season) {
                  return DropdownMenuItem<int>(
                    value: season,
                    child: Text(
                      '$season',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: isLoading
                    ? null
                    : (season) {
                        if (season != null) {
                          changeSeason(season);
                        }
                      },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const PolePositionDrawer(),
      
      appBar: const PolePositionAppBar(
        title: 'Calendrier',
      ),
      body: Column(
        children: [
          buildSeasonSelector(),

          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: isLoading ? null : loadRaces,
              icon: const Icon(Icons.refresh),
              tooltip: 'Actualiser',
            ),
          ),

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
                                onPressed: loadRaces,
                                child: const Text('Réessayer'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadRaces,
                        child: ListView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(

                                'SAISON $selectedSeason',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold
                                  
                                ),
                              ),
                            ),

                            if (races.isEmpty)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24),
                                  child: Text(
                                    'Aucun Grand Prix disponible.',
                                  ),
                                ),
                              ),

                            ...races.map(buildRace),

                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
