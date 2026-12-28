
import 'package:timezone/timezone.dart' as tz;

class Race {
  final int id;
  final int season;
  final int round;
  final String circuitImage;
  final String circuitImageSource;
  final String circuitImageSourceUrl;
  final String raceName;
  final DateTime raceDate;
  final String raceTime;
  final String circuitTimezone;

  Race({
    required this.id,
    required this.season,
    required this.round,
    required this.circuitImage,
    required this.circuitImageSource,
    required this.circuitImageSourceUrl,
    required this.raceName,
    required this.raceDate,
    required this.raceTime,
    required this.circuitTimezone,
  });

  factory Race.fromJson(Map<String, dynamic> json) {
    return Race(
      id: int.tryParse(json['id'].toString()) ?? 0,
      season: int.tryParse(json['season'].toString()) ?? 2026,
      round: int.tryParse(json['round'].toString()) ?? 0,
      circuitImage: json['circuit_image']?.toString() ?? '',
      circuitImageSource:
          json['circuit_image_source']?.toString() ?? '',
      circuitImageSourceUrl:
          json['circuit_image_source_url']?.toString() ?? '',
      raceName: json['race_name']?.toString() ?? '',
      raceDate: DateTime.parse(json['race_date'].toString()),
      raceTime: json['race_time']?.toString() ?? '',
      circuitTimezone:
          json['circuit_timezone']?.toString() ?? 'UTC',
    );
  }

  String get formattedDate {
    // La date de course est une date de calendrier :
    // on conserve sa date sans conversion de fuseau.
    final date = DateTime.parse(
      raceDate.toIso8601String().substring(0, 10),
    );

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  DateTime? get raceUtcDateTime {
    if (raceTime.isEmpty || raceTime == 'null') return null;

    try {
      final date = raceDate.toIso8601String().substring(0, 10);
      final dateParts = date.split('-');
      final timeParts = raceTime.split(':');

      return DateTime.utc(
        int.parse(dateParts[0]),
        int.parse(dateParts[1]),
        int.parse(dateParts[2]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );
    } catch (_) {
      return null;
    }
  }

  String get formattedCircuitTime {
    final utc = raceUtcDateTime;
    if (utc == null) return raceTime;

    try {
      final location = tz.getLocation(circuitTimezone);
      final circuitTime = tz.TZDateTime.from(utc, location);

      return '${circuitTime.hour.toString().padLeft(2, '0')}:'
          '${circuitTime.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return raceTime;
    }
  }

  String get formattedPhoneTime {
    final utc = raceUtcDateTime;
    if (utc == null) return raceTime;

    final phoneTime = utc.toLocal();

    return '${phoneTime.hour.toString().padLeft(2, '0')}:'
        '${phoneTime.minute.toString().padLeft(2, '0')}';
  }
}
