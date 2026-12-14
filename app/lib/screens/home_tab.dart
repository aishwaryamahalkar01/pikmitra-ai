import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'crop_recommendation_screen.dart';
import 'detection_screen.dart';
import 'farm_profile_screen.dart';
import 'market_screen.dart';
import 'schemes_screen.dart';
import 'water_screen.dart';
import 'weather_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<int>(
        valueListenable: Store.changes,
        builder: (context, _, __) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: AppColors.olive700,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      Store.location,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No new notifications')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 4),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _open(context, const WeatherScreen()),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [AppColors.olive700, AppColors.olive500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.wb_sunny,
                        size: 52,
                        color: Color(0xFFFFD54F),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '28°C',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Partly Cloudy',
                              style: TextStyle(color: Colors.white),
                            ),
                            Text(
                              'H:32°  L:20°',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      const SampleBadge(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                color: AppColors.olive100,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, ${Store.name}!',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.olive900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            "Let's grow together",
                            style: TextStyle(color: AppColors.olive900),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.agriculture,
                      size: 46,
                      color: AppColors.olive700,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.85,
                children: [
                  FeatureTile(
                    icon: Icons.document_scanner_outlined,
                    label: 'Crop Detection',
                    onTap: () => _open(context, const DetectionScreen()),
                  ),
                  FeatureTile(
                    icon: Icons.grass,
                    label: 'Crop Recommendation',
                    onTap: () =>
                        _open(context, const CropRecommendationScreen()),
                  ),
                  FeatureTile(
                    icon: Icons.cloud_outlined,
                    label: 'Weather Forecast',
                    onTap: () => _open(context, const WeatherScreen()),
                  ),
                  FeatureTile(
                    icon: Icons.water_drop_outlined,
                    label: 'Water Management',
                    onTap: () => _open(context, const WaterScreen()),
                  ),
                  FeatureTile(
                    icon: Icons.account_balance_outlined,
                    label: 'Govt. Schemes',
                    onTap: () => _open(context, const SchemesScreen()),
                  ),
                  FeatureTile(
                    icon: Icons.trending_up,
                    label: 'Market Prices',
                    onTap: () => _open(context, const MarketScreen()),
                  ),
                ],
              ),
              SectionTitle(
                'Farm Overview',
                action: 'View Details',
                onAction: () => _open(context, const FarmProfileScreen()),
              ),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.crop_square,
                      value: Store.landArea,
                      label: 'Farm Area',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      icon: Icons.eco,
                      value: Store.currentCrop,
                      label: 'Current Crop',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const AppCard(
                color: AppColors.olive50,
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome, color: AppColors.olive700),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Coming soon: AI farming assistant, voice help and '
                        'scan history.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
