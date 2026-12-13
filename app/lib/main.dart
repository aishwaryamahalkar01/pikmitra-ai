import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import 'advice.dart';

void main() => runApp(const PikMitraApp());

class PikMitraApp extends StatelessWidget {
  const PikMitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PikMitra AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class Prediction {
  final String label;
  final double confidence;
  Prediction(this.label, this.confidence);

  String get crop => label.split('___').first;
  String get problem => label.contains('___')
      ? label.split('___').last.replaceAll('_', ' ')
      : label;
  bool get isHealthy => problem.toLowerCase() == 'healthy';
}

class Classifier {
  static const int size = 224;
  late Interpreter _interpreter;
  late List<String> _labels;

  Future<void> load() async {
    _interpreter =
        await Interpreter.fromAsset('assets/model/pikmitra_model.tflite');
    final raw = await rootBundle.loadString('assets/model/labels.txt');
    _labels = raw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  List<Prediction> classify(File file) {
    final decoded = img.decodeImage(file.readAsBytesSync());
    if (decoded == null) {
      throw Exception('Could not read this image');
    }
    final oriented = img.bakeOrientation(decoded);
    final resized = img.copyResize(
      oriented,
      width: size,
      height: size,
      interpolation: img.Interpolation.linear,
    );

    // The model expects raw pixel values 0-255 (scaling is inside the model).
    final input = List.generate(
      1,
      (_) => List.generate(
        size,
        (y) => List.generate(size, (x) {
          final p = resized.getPixel(x, y);
          return [p.r.toDouble(), p.g.toDouble(), p.b.toDouble()];
        }),
      ),
    );
    final output = List.generate(1, (_) => List.filled(_labels.length, 0.0));

    _interpreter.run(input, output);

    final probs = output[0];
    final order = List.generate(probs.length, (i) => i)
      ..sort((a, b) => probs[b].compareTo(probs[a]));
    return order
        .take(3)
        .map((i) => Prediction(_labels[i], probs[i]))
        .toList();
  }

  void close() => _interpreter.close();
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  Widget _resultCard() {
    final top = _results.first;
    final unsure = top.confidence < 0.6;
    final color = top.isHealthy ? Colors.green : Colors.deepOrange;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(label: Text(top.crop)),
            const SizedBox(height: 8),
            Text(
              top.isHealthy ? 'Looks healthy' : top.problem,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: color, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: top.confidence,
              minHeight: 8,
              color: color,
            ),
            const SizedBox(height: 4),
            Text('Confidence: ${(top.confidence * 100).toStringAsFixed(1)}%'),
            if (unsure) ...[
              const SizedBox(height: 12),
              const Text(
                'The model is not sure about this photo. Try a clearer, '
                'closer photo of a single leaf in good light.',
                style: TextStyle(color: Colors.red),
              ),
            ],
            if (!unsure && _advice.get(top.label) != null)
              AdviceSection(advice: _advice.get(top.label)!),
            const Divider(height: 24),
            const Text('Other possibilities',
                style: TextStyle(fontWeight: FontWeight.w600)),
            for (final p in _results.skip(1))
              Text(
                '${p.crop}: ${p.problem}  '
                '(${(p.confidence * 100).toStringAsFixed(1)}%)',
              ),
            const SizedBox(height: 12),
            const Text(
              'This is an AI suggestion, not a final diagnosis. Confirm with '
              'your local agriculture officer before spraying any pesticide.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PikMitra AI')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 280,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: _image == null
                  ? const Center(
                      child: Text('Take or choose a photo of a leaf'),
                    )
                  : Image.file(_image!, fit: BoxFit.cover),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: (_ready && !_busy)
                        ? () => _pick(ImageSource.camera)
                        : null,
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: (_ready && !_busy)
                        ? () => _pick(ImageSource.gallery)
                        : null,
                    icon: const Icon(Icons.photo_library),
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
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_results.isNotEmpty) _resultCard(),
          ],
        ),
      ),
    );
  }
}
