import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

class WaterScreen extends StatelessWidget {
  const WaterScreen({super.key});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  static const _usage = [0.5, 0.3, 0.6, 0.45, 0.8];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Water Management')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ScreenBanner(
            icon: Icons.water_drop,
            title: 'Save Water,\nGrow More',
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Soil Moisture',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SampleBadge(),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  '68%',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppColors.olive700,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    value: 0.68,
                    minHeight: 10,
                    color: AppColors.olive700,
                    backgroundColor: AppColors.olive100,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Irrigation Suggestion',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text('Irrigate in next 2 days'),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Water plans are coming soon'),
                      ),
                    );
                  },
                  child: const Text('View Water Plan'),
                ),
              ],
            ),
          ),
          const SectionTitle('Water Usage History'),
          AppCard(
            child: SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (var i = 0; i < _days.length; i++)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 22,
                          height: 100 * _usage[i],
                          decoration: BoxDecoration(
                            color: AppColors.olive500,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _days[i],
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'This screen shows sample data for now. Real soil moisture and '
            'irrigation advice will be added later.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
