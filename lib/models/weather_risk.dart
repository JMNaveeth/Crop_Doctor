const List<String> kSriLankaRegions = [
  'Kandy',
  'Anuradhapura',
  'Jaffna',
  'Nuwara Eliya',
  'Hambantota',
  'Ratnapura',
  'Batticaloa',
  'Kurunegala',
  'Colombo',
  'Badulla',
];

class WeatherRisk {
  final String region;
  final double? latitude;
  final double? longitude;
  final double temperatureC;
  final double humidityPct;
  final double precipitationMm;
  final double windSpeedKmh;
  final String overallRisk; // low | medium | high
  final int riskScore;
  final String primaryThreat;
  final List<String> highRiskDiseases;
  final String preventiveAdvisory;
  final bool isLiveWeather;
  final bool isCurrentLocation;
  final DateTime? updatedAt;

  const WeatherRisk({
    required this.region,
    this.latitude,
    this.longitude,
    required this.temperatureC,
    required this.humidityPct,
    required this.precipitationMm,
    required this.windSpeedKmh,
    required this.overallRisk,
    required this.riskScore,
    required this.primaryThreat,
    required this.highRiskDiseases,
    required this.preventiveAdvisory,
    required this.isLiveWeather,
    this.isCurrentLocation = false,
    this.updatedAt,
  });

  factory WeatherRisk.fromJson(
    Map<String, dynamic> json, {
    bool isCurrentLocation = false,
    DateTime? updatedAt,
  }) {
    final rawLat = json['latitude'];
    final rawLon = json['longitude'];
    final rawTemp = json['temperature_c'];
    final rawHum = json['humidity_pct'];
    final rawPrecip = json['precipitation_mm'];
    final rawWind = json['wind_speed_kmh'];
    final rawScore = json['risk_score'];

    return WeatherRisk(
      region: json['region']?.toString() ?? 'Kandy',
      latitude: rawLat is num ? rawLat.toDouble() : null,
      longitude: rawLon is num ? rawLon.toDouble() : null,
      temperatureC: rawTemp is num ? rawTemp.toDouble() : 25.0,
      humidityPct: rawHum is num ? rawHum.toDouble() : 78.0,
      precipitationMm: rawPrecip is num ? rawPrecip.toDouble() : 2.0,
      windSpeedKmh: rawWind is num ? rawWind.toDouble() : 10.0,
      overallRisk: json['overall_risk']?.toString() ?? 'medium',
      riskScore: rawScore is num ? rawScore.toInt() : 50,
      primaryThreat: json['primary_threat']?.toString() ?? 'Balanced Field Conditions',
      highRiskDiseases: json['high_risk_diseases'] is List
          ? (json['high_risk_diseases'] as List).map((e) => e.toString()).toList()
          : const ['Routine Leaf Spot Monitoring'],
      preventiveAdvisory: json['preventive_advisory']?.toString() ??
          'Monitor foliage regularly in the morning and avoid excess moisture.',
      isLiveWeather: json['is_live_weather'] == true,
      isCurrentLocation: isCurrentLocation,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  WeatherRisk copyWith({
    String? region,
    double? latitude,
    double? longitude,
    bool? isCurrentLocation,
    DateTime? updatedAt,
  }) {
    return WeatherRisk(
      region: region ?? this.region,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      temperatureC: temperatureC,
      humidityPct: humidityPct,
      precipitationMm: precipitationMm,
      windSpeedKmh: windSpeedKmh,
      overallRisk: overallRisk,
      riskScore: riskScore,
      primaryThreat: primaryThreat,
      highRiskDiseases: highRiskDiseases,
      preventiveAdvisory: preventiveAdvisory,
      isLiveWeather: isLiveWeather,
      isCurrentLocation: isCurrentLocation ?? this.isCurrentLocation,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static const Map<String, ({double lat, double lon, double temp, double hum, double rain, double wind})>
      regionMeta = {
    'Kandy': (lat: 7.2906, lon: 80.6337, temp: 24.5, hum: 82.0, rain: 4.2, wind: 9.0),
    'Anuradhapura': (lat: 8.3114, lon: 80.4037, temp: 31.0, hum: 66.0, rain: 0.5, wind: 14.0),
    'Jaffna': (lat: 9.6615, lon: 80.0255, temp: 30.2, hum: 71.0, rain: 0.8, wind: 16.5),
    'Nuwara Eliya': (lat: 6.9497, lon: 80.7891, temp: 16.8, hum: 88.0, rain: 6.5, wind: 11.0),
    'Hambantota': (lat: 6.1429, lon: 81.1212, temp: 30.5, hum: 70.0, rain: 0.4, wind: 18.0),
    'Ratnapura': (lat: 6.7056, lon: 80.3847, temp: 26.8, hum: 86.0, rain: 7.8, wind: 8.5),
    'Batticaloa': (lat: 7.7310, lon: 81.6747, temp: 29.4, hum: 75.0, rain: 1.8, wind: 13.0),
    'Kurunegala': (lat: 7.4818, lon: 80.3609, temp: 28.6, hum: 76.0, rain: 2.4, wind: 10.5),
    'Colombo': (lat: 6.9271, lon: 79.8612, temp: 28.8, hum: 80.0, rain: 3.5, wind: 12.0),
    'Badulla': (lat: 6.9934, lon: 81.0550, temp: 23.0, hum: 79.0, rain: 3.0, wind: 9.5),
  };

  static WeatherRisk computeFromMetrics({
    required String region,
    double? latitude,
    double? longitude,
    required double tempC,
    required double humidityPct,
    required double precipMm,
    required double windKmh,
    required bool isLive,
    bool isCurrentLocation = false,
  }) {
    int score = 15;
    if (humidityPct >= 85) {
      score += 40;
    } else if (humidityPct >= 75) {
      score += 28;
    } else if (humidityPct >= 65) {
      score += 15;
    }

    if (precipMm >= 5.0) {
      score += 25;
    } else if (precipMm >= 1.0) {
      score += 15;
    } else if (precipMm > 0.1) {
      score += 8;
    }

    if (tempC >= 18.0 && tempC <= 27.5) {
      score += 15;
    } else if (tempC > 27.5) {
      score += 8;
    }

    if (windKmh >= 15.0) score += 5;
    score = score.clamp(5, 98);

    final overallRisk = score >= 65 ? 'high' : (score >= 40 ? 'medium' : 'low');

    String primaryThreat;
    List<String> highRiskDiseases;
    String advisory;

    if (humidityPct >= 80 && tempC <= 22.0) {
      primaryThreat = 'Cool-Wet Blight & Blister Outbreak';
      highRiskDiseases = const ['Potato Late Blight', 'Tea Blister Blight', 'Tomato Late Blight'];
      advisory =
          'High leaf wetness risk. Avoid overhead irrigation, ensure canopy airflow, and inspect lower leaves early morning.';
    } else if (humidityPct >= 78 || precipMm >= 2.0) {
      primaryThreat = 'Warm Humid Fungal & Bacterial Spread';
      highRiskDiseases = const ['Mango Anthracnose', 'Paddy Rice Blast', 'Banana Black Sigatoka'];
      advisory =
          'Warm humid conditions favor spore germination and rain-splash spread. Prune dense foliage and apply preventive copper spray before rain.';
    } else if (tempC >= 29.0 && humidityPct < 72) {
      primaryThreat = 'Dry-Heat Vector & Mildew Stress';
      highRiskDiseases = const ['Mango Powdery Mildew', 'Tomato Yellow Leaf Curl', 'Pepper Bacterial Spot'];
      advisory =
          'Warm drier weather increases whitefly/thrip vector activity. Mulch root zones and inspect leaf undersides regularly.';
    } else {
      primaryThreat = 'Balanced Field Conditions';
      highRiskDiseases = const ['Routine Leaf Spot Monitoring', 'Early Pest Scouting'];
      advisory =
          'Current weather poses low-to-moderate pathogen pressure. Maintain routine morning scouting and balanced nutrition.';
    }

    return WeatherRisk(
      region: region,
      latitude: latitude,
      longitude: longitude,
      temperatureC: double.parse(tempC.toStringAsFixed(1)),
      humidityPct: double.parse(humidityPct.toStringAsFixed(1)),
      precipitationMm: double.parse(precipMm.toStringAsFixed(1)),
      windSpeedKmh: double.parse(windKmh.toStringAsFixed(1)),
      overallRisk: overallRisk,
      riskScore: score,
      primaryThreat: primaryThreat,
      highRiskDiseases: highRiskDiseases,
      preventiveAdvisory: advisory,
      isLiveWeather: isLive,
      isCurrentLocation: isCurrentLocation,
      updatedAt: DateTime.now(),
    );
  }

  factory WeatherRisk.offlineFallback(
    String region, {
    double? latitude,
    double? longitude,
    bool isCurrentLocation = false,
  }) {
    final m = regionMeta[region] ?? regionMeta['Kandy']!;
    return computeFromMetrics(
      region: isCurrentLocation ? region : (regionMeta.containsKey(region) ? region : 'Kandy'),
      latitude: latitude ?? m.lat,
      longitude: longitude ?? m.lon,
      tempC: m.temp,
      humidityPct: m.hum,
      precipMm: m.rain,
      windKmh: m.wind,
      isLive: false,
      isCurrentLocation: isCurrentLocation,
    );
  }
}
