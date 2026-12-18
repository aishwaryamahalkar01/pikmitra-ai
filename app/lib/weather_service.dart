import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'store.dart';

/// A place returned by the Open-Meteo search (geocoding) service.
class GeoPlace {
  final String name;
  final String? admin1;
  final String? country;
  final double lat;
  final double lon;

  GeoPlace({
    required this.name,
    required this.admin1,
    required this.country,
    required this.lat,
    required this.lon,
  });

  String get label {
    final parts = <String>[name];
    final a = admin1;
    if (a != null && a.isNotEmpty) parts.add(a);
    final c = country;
    if (c != null && c.isNotEmpty) parts.add(c);
    return parts.join(', ');
  }
}

class DayForecast {
  final DateTime date;
  final double max;
  final double min;
  final int code;
  final int? rainChance;

  DayForecast({
    required this.date,
    required this.max,
    required this.min,
    required this.code,
    required this.rainChance,
  });
}

class WeatherData {
  final double temp;
  final int code;
  final List<DayForecast> days;

  WeatherData({required this.temp, required this.code, required this.days});

  factory WeatherData.fromJson(Map<String, dynamic> j) {
    final current = j['current'] as Map<String, dynamic>;
    final daily = j['daily'] as Map<String, dynamic>;
    final times = List<String>.from(daily['time'] as List);
    final codes = daily['weather_code'] as List;
    final maxes = daily['temperature_2m_max'] as List;
    final mins = daily['temperature_2m_min'] as List;
    final rain = daily['precipitation_probability_max'] as List;

    final days = List.generate(times.length, (i) {
      final r = rain[i];
      return DayForecast(
        date: DateTime.parse(times[i]),
        max: (maxes[i] as num).toDouble(),
        min: (mins[i] as num).toDouble(),
        code: (codes[i] as num).toInt(),
        rainChance: r == null ? null : (r as num).toInt(),
      );
    });

    return WeatherData(
      temp: (current['temperature_2m'] as num).toDouble(),
      code: (current['weather_code'] as num).toInt(),
      days: days,
    );
  }
}

class WeatherInfo {
  final String text;
  final IconData icon;
  const WeatherInfo(this.text, this.icon);
}

/// Turns a WMO weather code (used by Open-Meteo) into text and an icon.
WeatherInfo describeWeather(int code) {
  if (code == 0) return const WeatherInfo('Clear sky', Icons.wb_sunny);
  if (code == 1) return const WeatherInfo('Mainly clear', Icons.wb_sunny);
  if (code == 2) return const WeatherInfo('Partly cloudy', Icons.wb_cloudy);
  if (code == 3) return const WeatherInfo('Overcast', Icons.cloud);
  if (code == 45 || code == 48) {
    return const WeatherInfo('Fog', Icons.blur_on);
  }
  if (code >= 51 && code <= 57) {
    return const WeatherInfo('Drizzle', Icons.grain);
  }
  if (code >= 61 && code <= 67) {
    return const WeatherInfo('Rain', Icons.water_drop);
  }
  if (code >= 71 && code <= 77) {
    return const WeatherInfo('Snow', Icons.ac_unit);
  }
  if (code >= 80 && code <= 82) {
    return const WeatherInfo('Rain showers', Icons.umbrella);
  }
  if (code == 85 || code == 86) {
    return const WeatherInfo('Snow showers', Icons.ac_unit);
  }
  if (code >= 95) {
    return const WeatherInfo('Thunderstorm', Icons.thunderstorm);
  }
  return const WeatherInfo('Unknown', Icons.help_outline);
}

class WeatherService {
  static const _timeout = Duration(seconds: 15);

  static Future<List<GeoPlace>> searchPlaces(String query) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '8',
      'language': 'en',
      'format': 'json',
    });
    final res = await http.get(uri).timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('Search failed (${res.statusCode})');
    }
    final data = json.decode(res.body) as Map<String, dynamic>;
    final results = (data['results'] as List?) ?? [];
    return results.map((r) {
      final m = r as Map<String, dynamic>;
      return GeoPlace(
        name: m['name'] as String,
        admin1: m['admin1'] as String?,
        country: m['country'] as String?,
        lat: (m['latitude'] as num).toDouble(),
        lon: (m['longitude'] as num).toDouble(),
      );
    }).toList();
  }

  static Future<WeatherData> fetch(double lat, double lon) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toString(),
      'longitude': lon.toString(),
      'current': 'temperature_2m,weather_code',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_probability_max',
      'timezone': 'auto',
      'forecast_days': '5',
    });
    final res = await http.get(uri).timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('Weather request failed (${res.statusCode})');
    }
    return WeatherData.fromJson(json.decode(res.body) as Map<String, dynamic>);
  }
}

/// Shared weather state so the Home card and the Weather screen stay in sync.
class WeatherState extends ChangeNotifier {
  WeatherState._();
  static final WeatherState instance = WeatherState._();

  WeatherData? data;
  bool loading = false;
  String? error;
  DateTime? _fetchedAt;

  Future<void> load({bool force = false}) async {
    if (!Store.hasWeatherPlace) {
      data = null;
      error = null;
      notifyListeners();
      return;
    }
    if (loading) return;
    final fetchedAt = _fetchedAt;
    if (!force &&
        data != null &&
        fetchedAt != null &&
        DateTime.now().difference(fetchedAt) < const Duration(minutes: 30)) {
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      data = await WeatherService.fetch(Store.weatherLat!, Store.weatherLon!);
      _fetchedAt = DateTime.now();
    } catch (e) {
      error = 'Could not load the weather. Check your internet connection.';
    }
    loading = false;
    notifyListeners();
  }
}
