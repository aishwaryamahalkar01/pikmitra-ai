import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

class _Price {
  final String crop;
  final String price;
  final bool up;
  const _Price(this.crop, this.price, this.up);
}

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  static const _ranges = ['Today', '7 Days', '30 Days'];
  static const _prices = [
    _Price('Soybean', '₹4,600 /qtl', true),
    _Price('Cotton', '₹7,200 /qtl', true),
    _Price('Onion', '₹1,800 /qtl', false),
  ];
  static const _trend = [0.30, 0.38, 0.35, 0.5, 0.48, 0.62, 0.7];

  String _range = 'Today';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Market Prices')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              for (final r in _ranges)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(r),
                    selected: r == _range,
                    selectedColor: AppColors.olive700,
                    labelStyle: TextStyle(
                      color: r == _range ? Colors.white : AppColors.text,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _range = r),
                  ),
                ),
              const Spacer(),
              const SampleBadge(),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in _prices)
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
                      child: const Icon(Icons.grain, color: AppColors.olive700),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.crop,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            p.price,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      p.up ? Icons.arrow_upward : Icons.arrow_downward,
                      color: p.up ? AppColors.olive500 : AppColors.danger,
                    ),
                  ],
                ),
              ),
            ),
          const SectionTitle('Price trend'),
          AppCard(
            child: SizedBox(
              height: 120,
              width: double.infinity,
              child: CustomPaint(painter: _SparklinePainter(_trend)),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'These prices are sample data for the layout. Live mandi prices '
            'will be connected later.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  _SparklinePainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.olive700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height * (1 - values[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values;
}
