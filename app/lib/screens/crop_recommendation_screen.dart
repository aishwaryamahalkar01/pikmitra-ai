import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

class CropInfo {
  final String name;
  final Set<String> soils;
  final Set<String> seasons;
  final int water; // 1 = low, 2 = moderate, 3 = high
  const CropInfo(this.name, this.soils, this.seasons, this.water);
}

// Basic starter rules. Replace with a model trained on real data later.
const List<CropInfo> _crops = [
  CropInfo('Cotton', {'Black', 'Red', 'Alluvial'}, {'Kharif'}, 2),
  CropInfo('Soybean', {'Black', 'Loamy'}, {'Kharif'}, 2),
  CropInfo('Tur (pigeon pea)', {'Black', 'Red', 'Loamy'}, {'Kharif'}, 1),
  CropInfo('Jowar (sorghum)', {'Black', 'Red'}, {'Kharif', 'Rabi'}, 1),
  CropInfo('Bajra (pearl millet)', {'Sandy', 'Red', 'Loamy'}, {'Kharif'}, 1),
  CropInfo('Groundnut', {'Sandy', 'Red', 'Loamy'}, {'Kharif', 'Summer'}, 2),
  CropInfo('Maize', {'Alluvial', 'Loamy', 'Red'}, {'Kharif', 'Summer'}, 2),
  CropInfo('Rice (paddy)', {'Alluvial', 'Black'}, {'Kharif'}, 3),
  CropInfo(
    'Sugarcane',
    {'Black', 'Alluvial', 'Loamy'},
    {'Kharif', 'Rabi', 'Summer'},
    3,
  ),
  CropInfo('Wheat', {'Alluvial', 'Black', 'Loamy'}, {'Rabi'}, 2),
  CropInfo('Gram (chickpea)', {'Black', 'Loamy', 'Red'}, {'Rabi'}, 1),
  CropInfo('Mustard', {'Alluvial', 'Loamy', 'Sandy'}, {'Rabi'}, 1),
  CropInfo(
    'Moong (green gram)',
    {'Loamy', 'Sandy', 'Red'},
    {'Kharif', 'Summer'},
    1,
  ),
  CropInfo('Onion', {'Loamy', 'Black', 'Alluvial'}, {'Kharif', 'Rabi'}, 2),
  CropInfo('Potato', {'Alluvial', 'Loamy'}, {'Rabi'}, 2),
  CropInfo(
    'Tomato',
    {'Loamy', 'Red', 'Alluvial'},
    {'Kharif', 'Rabi', 'Summer'},
    2,
  ),
];

class CropRecommendationScreen extends StatefulWidget {
  const CropRecommendationScreen({super.key});

  @override
  State<CropRecommendationScreen> createState() =>
      _CropRecommendationScreenState();
}

class _CropRecommendationScreenState extends State<CropRecommendationScreen> {
  static const _soils = ['Black', 'Red', 'Alluvial', 'Sandy', 'Loamy'];
  static const _seasons = ['Kharif', 'Rabi', 'Summer'];
  static const _waters = ['Low', 'Moderate', 'High'];

  String _soil = 'Black';
  String _season = 'Kharif';
  String _water = 'Moderate';
  List<CropInfo>? _results;

  String _waterLabel(int w) => _waters[w - 1];

  void _recommend() {
    final avail = _waters.indexOf(_water) + 1;
    final list = _crops
        .where(
          (c) =>
              c.soils.contains(_soil) &&
              c.seasons.contains(_season) &&
              c.water <= avail,
        )
        .toList();
    setState(() => _results = list);
  }

  Widget _chips(
    String title,
    List<String> options,
    String selected,
    ValueChanged<String> onSelect,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in options)
                ChoiceChip(
                  label: Text(o),
                  selected: o == selected,
                  selectedColor: AppColors.olive700,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: o == selected ? Colors.white : AppColors.text,
                  ),
                  onSelected: (_) => onSelect(o),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crop Recommendation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ScreenBanner(
            icon: Icons.grass,
            title: 'What to grow?',
            subtitle: 'Tell us about your farm',
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Farm Details',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                _chips(
                  'Soil type',
                  _soils,
                  _soil,
                  (v) => setState(() => _soil = v),
                ),
                _chips(
                  'Season',
                  _seasons,
                  _season,
                  (v) => setState(() => _season = v),
                ),
                _chips(
                  'Water availability',
                  _waters,
                  _water,
                  (v) => setState(() => _water = v),
                ),
                FilledButton(
                  onPressed: _recommend,
                  child: const Text('Get Recommendations'),
                ),
              ],
            ),
          ),
          if (_results != null) ...[
            const SectionTitle('Recommended Crops'),
            if (_results!.isEmpty)
              const AppCard(
                child: Text(
                  'No crop matched these choices. Try a different soil, '
                  'season or water level.',
                ),
              ),
            for (final c in _results!)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.olive100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.eco, color: AppColors.olive700),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Water need: ${_waterLabel(c.water)}',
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
              ),
            const SizedBox(height: 6),
            const Text(
              'These are basic suggestions from simple rules about soil, '
              'season and water. Please check with your local agriculture '
              'officer or KVK before deciding what to sow.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}
