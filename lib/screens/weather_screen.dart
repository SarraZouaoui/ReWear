
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/weather_service.dart';
import '../providers/wardrobe_provider.dart';
import '../models/clothing.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController cityController = TextEditingController();

  final WeatherService weatherService = WeatherService();

  WeatherInfo? weather;
  bool isLoading = false;
  String? errorMessage;

  List<Clothing> recommendedClothes = [];
  bool hasRecommended = false;

  Future<void> searchWeather() async {
    final city = cityController.text.trim();

    if (city.isEmpty) {
      setState(() {
        errorMessage = 'Veuillez saisir une ville.';
        weather = null;
        recommendedClothes = [];
        hasRecommended = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      recommendedClothes = [];
      hasRecommended = false;
    });

    try {
      final result = await weatherService.getWeather(city);

      if (!mounted) return;

      setState(() {
        weather = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        weather = null;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  IconData getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if ([1, 2, 3].contains(code)) return Icons.cloud_rounded;
    if ([45, 48].contains(code)) return Icons.foggy;
    if (code >= 51 && code <= 67) return Icons.grain_rounded;
    if (code >= 71 && code <= 77) return Icons.ac_unit_rounded;
    if (code >= 80 && code <= 82) return Icons.water_drop_rounded;
    if (code >= 95) return Icons.thunderstorm_rounded;

    return Icons.cloud_outlined;
  }

  void recommendOutfit() {
    final clothes = context.read<WardrobeProvider>().clothes;

    if (weather == null || clothes.isEmpty) {
      setState(() {
        recommendedClothes = [];
        hasRecommended = true;
      });
      return;
    }

    final temperature = weather!.temperature;

    String season;

    if (temperature >= 25) {
      season = 'Été';
    } else if (temperature >= 18) {
      season = 'Printemps';
    } else if (temperature >= 10) {
      season = 'Automne';
    } else {
      season = 'Hiver';
    }

    final seasonalClothes = clothes
        .where((item) => item.season == season)
        .toList();

    final List<Clothing> result = [];

    Clothing? findClothing(String category) {
      for (final item in seasonalClothes) {
        if (item.category == category) {
          return item;
        }
      }
      return null;
    }

    if (season == 'Été') {
      final dress = findClothing('Robe');

      if (dress != null) {
        result.add(dress);
      } else {
        final top = findClothing('Haut');
        final bottom = findClothing('Bas');

        if (top != null) result.add(top);
        if (bottom != null) result.add(bottom);
      }
    } else {
      final top = findClothing('Haut');
      final bottom = findClothing('Bas');

      if (top != null) result.add(top);
      if (bottom != null) result.add(bottom);

      if (season == 'Automne' || season == 'Hiver') {
        final coat = findClothing('Manteau') ??
            findClothing('Veste');

        if (coat != null) result.add(coat);
      }
    }

    final shoes = findClothing('Chaussures');
    if (shoes != null) result.add(shoes);

    setState(() {
      recommendedClothes = result;
      hasRecommended = true;
    });
  }

  Widget clothingImage(Clothing clothing) {
    if (clothing.image.startsWith('base64:')) {
      return Image.memory(
        base64Decode(clothing.image.substring(7)),
        width: 75,
        height: 75,
        fit: BoxFit.cover,
      );
    }

    return Image.asset(
      clothing.image,
      width: 75,
      height: 75,
      fit: BoxFit.cover,
    );
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Check the weather',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Enter your city to discover the current weather.',
              style: TextStyle(
                fontSize: 13,
                color: colors.onSurface.withValues(alpha: 0.6),
              ),
            ),

            const SizedBox(height: 22),

            TextField(
              controller: cityController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => searchWeather(),
              decoration: InputDecoration(
                hintText: 'Enter a city...',
                prefixIcon: const Icon(Icons.location_city),
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : searchWeather,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Search weather'),
              ),
            ),

            const SizedBox(height: 25),

            if (errorMessage != null)
              Center(
                child: Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            if (weather != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Text(
                      weather!.city,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Icon(
                      getWeatherIcon(weather!.weatherCode),
                      size: 75,
                      color: colors.primary,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      '${weather!.temperature.toStringAsFixed(1)} °C',
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      weather!.condition,
                      style: const TextStyle(fontSize: 16),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      'Feels like ${weather!.feelsLike.toStringAsFixed(1)} °C',
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),

            if (weather != null) ...[
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: recommendOutfit,
                  icon: const Icon(Icons.checkroom),
                  label: const Text('Proposer une tenue'),
                ),
              ),
            ],

            if (hasRecommended) ...[
              const SizedBox(height: 25),

              const Text(
                'Recommended outfit',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              if (recommendedClothes.isEmpty)
                const Text(
                  'Aucun vêtement adapté trouvé dans votre garde-robe pour cette saison.',
                )
              else
                ...recommendedClothes.map(
                  (clothing) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: clothingImage(clothing),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                clothing.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${clothing.category} • ${clothing.color}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colors.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
