import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class FarmProfileScreen extends StatelessWidget {
  const FarmProfileScreen({super.key});

  Future<void> _edit(BuildContext context) async {
    final farm = TextEditingController(text: Store.farmName);
    final area = TextEditingController(
      text: Store.landArea == 'Not set' ? '' : Store.landArea,
    );
    final location = TextEditingController(text: Store.location);
    final crop = TextEditingController(
      text: Store.currentCrop == 'Not set' ? '' : Store.currentCrop,
    );

    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit farm details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: farm,
                decoration: const InputDecoration(hintText: 'Farm name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: area,
                decoration: const InputDecoration(
                  hintText: 'Land area (for example 2.5 acres)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: location,
                decoration: const InputDecoration(hintText: 'Location'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: crop,
                decoration: const InputDecoration(hintText: 'Current crop'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (save == true) {
      if (farm.text.trim().isNotEmpty)
        await Store.setFarmName(farm.text.trim());
      await Store.setLandArea(
        area.text.trim().isEmpty ? 'Not set' : area.text.trim(),
      );
      if (location.text.trim().isNotEmpty) {
        await Store.setLocation(location.text.trim());
      }
      await Store.setCurrentCrop(
        crop.text.trim().isEmpty ? 'Not set' : crop.text.trim(),
      );
    }
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.olive700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Farm')),
      body: ValueListenableBuilder<int>(
        valueListenable: Store.changes,
        builder: (context, _, __) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ScreenBanner(
                icon: Icons.agriculture,
                title: Store.farmName,
                subtitle: Store.location,
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  children: [
                    _row(Icons.home_work_outlined, 'Farm name', Store.farmName),
                    const Divider(height: 1),
                    _row(Icons.crop_square, 'Land area', Store.landArea),
                    const Divider(height: 1),
                    _row(
                      Icons.location_on_outlined,
                      'Location',
                      Store.location,
                    ),
                    const Divider(height: 1),
                    _row(Icons.eco_outlined, 'Current crop', Store.currentCrop),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _edit(context),
                child: const Text('Edit Profile'),
              ),
            ],
          );
        },
      ),
    );
  }
}
