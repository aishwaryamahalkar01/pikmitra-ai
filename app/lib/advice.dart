import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

class Advice {
  final String name;
  final String type;
  final String about;
  final String symptoms;
  final String cause;
  final List<String> whatToDo;
  final List<String> prevention;

  Advice({
    required this.name,
    required this.type,
    required this.about,
    required this.symptoms,
    required this.cause,
    required this.whatToDo,
    required this.prevention,
  });
}

class AdviceRepository {
  Map<String, dynamic> _data = {};

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/data/advice.json');
    _data = json.decode(raw) as Map<String, dynamic>;
  }

  Advice? get(String label, {String lang = 'en'}) {
    final entry = _data[label] as Map<String, dynamic>?;
    if (entry == null) return null;
    final text = (entry[lang] ?? entry['en']) as Map<String, dynamic>;
    return Advice(
      name: text['name'] as String,
      type: text['type'] as String,
      about: text['about'] as String,
      symptoms: text['symptoms'] as String,
      cause: text['cause'] as String,
      whatToDo: List<String>.from(text['what_to_do'] as List),
      prevention: List<String>.from(text['prevention'] as List),
    );
  }
}

class AdviceSection extends StatelessWidget {
  final Advice advice;
  const AdviceSection({super.key, required this.advice});

  Widget _block(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }

  Widget _bullets(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('•  '),
                Expanded(child: Text(item)),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24),
        Text(
          '${advice.name}  ·  ${advice.type}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(advice.about),
        _block('What you may see', Text(advice.symptoms)),
        _block('Why it happens', Text(advice.cause)),
        _block('What to do', _bullets(advice.whatToDo)),
        _block('How to prevent it', _bullets(advice.prevention)),
        _block(
          'About sprays',
          const Text(
            'For the right pesticide or fungicide and its dose, ask your '
            'local Krishi Vigyan Kendra (KVK) or agriculture officer, and '
            'always follow the product label.',
          ),
        ),
      ],
    );
  }
}
