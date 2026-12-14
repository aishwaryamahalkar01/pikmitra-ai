import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import 'schemes_screen.dart';

class SchemeDetailScreen extends StatelessWidget {
  final Scheme scheme;
  const SchemeDetailScreen({super.key, required this.scheme});

  Widget _bullets(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 18,
                  color: AppColors.olive700,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(item)),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scheme Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ScreenBanner(icon: scheme.icon, title: scheme.title),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(scheme.about),
                const SizedBox(height: 16),
                const Text(
                  'Eligibility',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                _bullets(scheme.eligibility),
                const SizedBox(height: 12),
                const Text(
                  'How to apply',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                _bullets(scheme.howToApply),
                const SizedBox(height: 12),
                const Text(
                  'Official source',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(scheme.portal),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Check the official source for the latest rules, amounts and '
            'last dates before you apply.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
