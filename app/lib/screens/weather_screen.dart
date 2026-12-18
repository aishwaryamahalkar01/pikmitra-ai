import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../weather_service.dart';
import '../widgets.dart';
import 'place_search_sheet.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    WeatherState.instance.load();
  }

  Future<void> _choosePlace() async {
    final place = await showModalBottomSheet<GeoPlace>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const PlaceSearchSheet(),
    );
    if (place == null) return;
    await Store.setWeatherPlace(place.label, place.lat, place.lon);
    await Store.setLocation(place.label);
    await WeatherState.instance.load(force: true);
  }

  /// Simple rule-based farming alert from the forecast.
  _FarmAlert? _alert(WeatherData d) {
    for (var i = 0; i < d.days.length && i < 2; i++) {
      final r = d.days[i].rainChance;
      if (r != null && r >= 60) {
        final when = i == 0 ? 'today' : 'tomorrow';
        return _FarmAlert(
          'Rain likely $when',
          'There is a $r% chance of rain $when. Avoid spraying pesticides or '
              'fertiliser before rain, and check that water can drain from '
              'your field.',
          Icons.umbrella,
        );
      }
    }
    for (var i = 0; i < d.days.length && i < 3; i++) {
      if (d.days[i].max >= 38) {
        return _FarmAlert(
          'Very hot weather',
          'Daytime temperatures may reach ${d.days[i].max.round()}°C. '
              'Irrigate early in the morning or in the evening, and watch '
              'young plants for wilting.',
          Icons.thermostat,
        );
      }
    }
    return null;
  }

  Widget _message({
    required IconData icon,
    required String title,
    required String text,
    required String button,
    required VoidCallback onPressed,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.olive500),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onPressed, child: Text(button)),
          ],
        ),
      ),
    );
  }

  Widget _content(WeatherData d) {
    final info = describeWeather(d.code);
    final alert = _alert(d);

    return RefreshIndicator(
      onRefresh: () => WeatherState.instance.load(force: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [AppColors.olive700, AppColors.olive500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        Store.weatherPlace,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Icon(info.icon, size: 64, color: const Color(0xFFFFD54F)),
                const SizedBox(height: 6),
                Text(
                  '${d.temp.round()}°C',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  info.text,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'H:${d.days.first.max.round()}°  '
                  'L:${d.days.first.min.round()}°',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SectionTitle('5-day forecast'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            child: Row(
              children: [
                for (var i = 0; i < d.days.length; i++)
                  Expanded(child: _dayColumn(d.days[i], i == 0)),
              ],
            ),
          ),
          if (alert != null) ...[
            const SizedBox(height: 14),
            AppCard(
              color: const Color(0xFFFFF3E0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(alert.icon, color: AppColors.warn),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(alert.message),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SectionTitle('Farming tip'),
          const AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, color: AppColors.olive700),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Spray in calm, dry weather, early in the morning or in '
                    'the evening. Avoid spraying when it is windy or about '
                    'to rain.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Weather data by Open-Meteo.com. Pull down to refresh.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _dayColumn(DayForecast f, bool today) {
    final info = describeWeather(f.code);
    final label = today ? 'Today' : _dayNames[f.date.weekday - 1];
    final rain = f.rainChance;
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Icon(info.icon, color: AppColors.olive700),
        const SizedBox(height: 6),
        Text(
          '${f.max.round()}°',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        Text(
          '${f.min.round()}°',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          rain == null ? '' : '$rain%',
          style: const TextStyle(fontSize: 11, color: AppColors.olive500),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Forecast'),
        actions: [
          IconButton(
            tooltip: 'Change location',
            icon: const Icon(Icons.edit_location_alt_outlined),
            onPressed: _choosePlace,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: WeatherState.instance,
        builder: (context, _) {
          final w = WeatherState.instance;
          if (!Store.hasWeatherPlace) {
            return _message(
              icon: Icons.add_location_alt_outlined,
              title: 'Set your location',
              text:
                  'Choose your village or city to see the live weather '
                  'forecast for your farm.',
              button: 'Choose location',
              onPressed: _choosePlace,
            );
          }
          if (w.data != null) return _content(w.data!);
          if (w.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          return _message(
            icon: Icons.cloud_off,
            title: 'Weather unavailable',
            text: w.error ?? 'Something went wrong.',
            button: 'Try again',
            onPressed: () => WeatherState.instance.load(force: true),
          );
        },
      ),
    );
  }
}

class _FarmAlert {
  final String title;
  final String message;
  final IconData icon;
  _FarmAlert(this.title, this.message, this.icon);
}
