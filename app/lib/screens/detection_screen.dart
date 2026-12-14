import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../advice.dart';
import '../classifier.dart';
import '../theme.dart';
import '../widgets.dart';

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  final _classifier = Classifier();
  final _advice = AdviceRepository();
  final _picker = ImagePicker();
  bool _ready = false;
  bool _busy = false;
  File? _image;
  List<Prediction> _results = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await _classifier.load();
      await _advice.load();
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) setState(() => _error = 'Model failed to load: $e');
    }
  }

  @override
  void dispose() {
    _classifier.close();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 90,
    );
    if (picked == null) return;

    setState(() {
      _image = File(picked.path);
      _busy = true;
      _results = [];
      _error = null;
    });

    // Let the loading spinner draw before the heavy work starts.
    await Future.delayed(const Duration(milliseconds: 50));

    try {
      final r = _classifier.classify(File(picked.path));
      if (!mounted) return;
      setState(() {
        _results = r;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not analyse the photo: $e';
        _busy = false;
      });
    }
  }

  Widget _frame() {
    return Container(
      height: 260,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.olive50,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_image == null)
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.eco, size: 56, color: AppColors.olive200),
                  SizedBox(height: 8),
                  Text(
                    'Take or choose a photo of a leaf',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            )
          else
            Image.file(_image!, fit: BoxFit.cover),
          Positioned.fill(
            child: CustomPaint(
              painter: _CornerPainter(
                _image == null ? AppColors.olive500 : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultCard() {
    final top = _results.first;
    final unsure = top.confidence < 0.6;
    final color = top.isHealthy ? AppColors.olive700 : AppColors.warn;
    final advice = _advice.get(top.label);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Result',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Chip(
            label: Text(top.crop),
            backgroundColor: AppColors.olive100,
            side: BorderSide.none,
          ),
          const SizedBox(height: 6),
          Text(
            top.isHealthy ? 'Looks healthy' : top.problem,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: top.confidence,
              minHeight: 8,
              color: color,
              backgroundColor: AppColors.olive100,
            ),
          ),
          const SizedBox(height: 4),
          Text('Confidence: ${(top.confidence * 100).toStringAsFixed(1)}%'),
          if (unsure) ...[
            const SizedBox(height: 12),
            const Text(
              'The model is not sure about this photo. Try a clearer, '
              'closer photo of a single leaf in good light.',
              style: TextStyle(color: AppColors.danger),
            ),
          ],
          if (!unsure && advice != null) AdviceSection(advice: advice),
          const Divider(height: 24),
          const Text(
            'Other possibilities',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          for (final p in _results.skip(1))
            Text(
              '${p.crop}: ${p.problem}  '
              '(${(p.confidence * 100).toStringAsFixed(1)}%)',
            ),
          const SizedBox(height: 12),
          const Text(
            'This is an AI suggestion, not a final diagnosis. Confirm with '
            'your local agriculture officer before spraying any pesticide.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crop Detection')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _frame(),
            const SizedBox(height: 16),
            const Text(
              'Upload or Capture Image',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: (_ready && !_busy)
                        ? () => _pick(ImageSource.camera)
                        : null,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: (_ready && !_busy)
                        ? () => _pick(ImageSource.gallery)
                        : null,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!_ready && _error == null)
              const Center(child: CircularProgressIndicator()),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            if (_results.isNotEmpty) _resultCard(),
          ],
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  _CornerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const m = 18.0;
    const l = 34.0;
    final w = size.width;
    final h = size.height;

    canvas.drawLine(const Offset(m, m), const Offset(m + l, m), p);
    canvas.drawLine(const Offset(m, m), const Offset(m, m + l), p);

    canvas.drawLine(Offset(w - m, m), Offset(w - m - l, m), p);
    canvas.drawLine(Offset(w - m, m), Offset(w - m, m + l), p);

    canvas.drawLine(Offset(m, h - m), Offset(m + l, h - m), p);
    canvas.drawLine(Offset(m, h - m), Offset(m, h - m - l), p);

    canvas.drawLine(Offset(w - m, h - m), Offset(w - m - l, h - m), p);
    canvas.drawLine(Offset(w - m, h - m), Offset(w - m, h - m - l), p);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) =>
      oldDelegate.color != color;
}
