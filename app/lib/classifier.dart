import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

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
    _interpreter = await Interpreter.fromAsset(
      'assets/model/pikmitra_model.tflite',
    );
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
    return order.take(3).map((i) => Prediction(_labels[i], probs[i])).toList();
  }

  void close() => _interpreter.close();
}
