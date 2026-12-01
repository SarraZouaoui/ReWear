
import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherInfo {
  final String city;
  final double temperature;
  final double feelsLike;
  final int weatherCode;

  WeatherInfo({
    required this.city,
    required this.temperature,
    required this.feelsLike,
    required this.weatherCode,
  });

  String get condition {
    if (weatherCode == 0) return 'Ciel dégagé';
    if ([1, 2, 3].contains(weatherCode)) return 'Nuageux';
    if ([45, 48].contains(weatherCode)) return 'Brouillard';
    if (weatherCode >= 51 && weatherCode <= 67) return 'Pluie';
    if (weatherCode >= 71 && weatherCode <= 77) return 'Neige';
    if (weatherCode >= 80 && weatherCode <= 82) return 'Averses';
    if (weatherCode >= 85 && weatherCode <= 86) return 'Averses de neige';
    if (weatherCode >= 95) return 'Orage';

    return 'Conditions inconnues';
  }
}

class WeatherService {
  Future<WeatherInfo> getWeather(String city) async {
    // 1. Rechercher les coordonnées de la ville
    final geoUrl = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': city,
        'count': '1',
        'language': 'fr',
        'format': 'json',
      },
    );

    final geoResponse = await http.get(geoUrl);

    if (geoResponse.statusCode != 200) {
      throw Exception('Erreur lors de la recherche de la ville');
    }

    final geoData = jsonDecode(geoResponse.body);
    final results = geoData['results'];

    if (results == null || results.isEmpty) {
      throw Exception('Ville introuvable');
    }

    final latitude = results[0]['latitude'];
    final longitude = results[0]['longitude'];
    final cityName = results[0]['name'];

    // 2. Récupérer la météo
    final weatherUrl = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current': 'temperature_2m,apparent_temperature,weather_code',
        'timezone': 'auto',
      },
    );

    final weatherResponse = await http.get(weatherUrl);

    if (weatherResponse.statusCode != 200) {
      throw Exception('Erreur lors de la récupération de la météo');
    }

    final weatherData = jsonDecode(weatherResponse.body);
    final current = weatherData['current'];

    return WeatherInfo(
      city: cityName,
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      weatherCode: current['weather_code'] as int,
    );
  }
}
