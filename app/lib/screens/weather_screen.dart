import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  static const _days = [
    ['Mon', '30°', '20°'],
    ['Tue', '31°', '21°'],
    ['Wed', '32°', '22°'],
    ['Thu', '31°', '21°'],
    ['Fri', '30°', '20°'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather Forecast')),
      body: ListView(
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
            child: const Column(
              children: [
                Align(alignment: Alignment.centerRight, child: SampleBadge()),
                Icon(Icons.wb_sunny, size: 64, color: Color(0xFFFFD54F)),
                SizedBox(height: 6),
                Text(
                  '28°C',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Partly Cloudy',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
          const SectionTitle('5-day forecast'),
          AppCard(
            child: Row(
              children: [
                for (final d in _days)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          d[0],
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        const Icon(
                          Icons.wb_cloudy_outlined,
                          color: AppColors.olive700,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          d[1],
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          d[2],
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            color: const Color(0xFFFFF3E0),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: AppColors.warn),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weather alert',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text('Heavy rainfall expected tomorrow.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Farming tips'),
          const AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, color: AppColors.olive700),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Avoid spraying pesticides during rainfall.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'This screen shows sample data for now. Live weather for your '
            'location will be connected next.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
