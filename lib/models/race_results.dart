
class RaceResult {
  final int id;
  final int? position;
  final String? positionText;
  final int? number;
  final int? gridPosition;
  final int? points;
  final int? laps;
  final String? status;
  final String? raceTime;
  final String? fastestLapTime;
  final int? fastestLapRank;
  final int? fastestLapNumber;
  final int driverId;
  final String? code;
  final String firstName;
  final String lastName;
  final String? imageUrl;
  final String? flag;
  final String? gap;

  RaceResult({
    required this.id,
    this.position,
    this.positionText,
    this.number,
    this.gridPosition,
    this.points,
    this.laps,
    this.status,
    this.raceTime,
    this.fastestLapTime,
    this.fastestLapRank,
    this.fastestLapNumber,
    required this.driverId,
    this.code,
    required this.firstName,
    required this.lastName,
    this.imageUrl,
    this.flag,
    this.gap,
  });

  factory RaceResult.fromJson(Map<String, dynamic> json) {
    int? toInt(dynamic value) {
      if (value == null) return null;
      return int.tryParse(value.toString());
    }

    return RaceResult(
      id: toInt(json['id']) ?? 0,
      position: toInt(json['position']),
      positionText: json['position_text']?.toString(),
      number: toInt(json['number']),
      gridPosition: toInt(json['grid_position']),
      points: toInt(json['points']),
      laps: toInt(json['laps']),
      status: json['status']?.toString(),
      raceTime: json['race_time']?.toString(),
      fastestLapTime: json['fastest_lap_time']?.toString(),
      fastestLapRank: toInt(json['fastest_lap_rank']),
      fastestLapNumber: toInt(json['fastest_lap_number']),
      driverId: toInt(json['driver_id']) ?? 0,
      code: json['code']?.toString(),
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      flag: json['flag']?.toString(),
      gap: json['gap']?.toString(),
    );
  }
}
