import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  static const _options = [
    ['en', 'English'],
    ['mr', 'मराठी'],
    ['hi', 'हिंदी'],
  ];

  late String _selected = Store.lang;

  Future<void> _save() async {
    await Store.setLang(_selected);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Saved. Marathi and Hindi translations are coming soon.'),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Language')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Choose your preferred language',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          for (final o in _options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                color: _selected == o[0] ? AppColors.olive100 : Colors.white,
                onTap: () => setState(() => _selected = o[0]),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        o[1],
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      _selected == o[0]
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: AppColors.olive700,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
