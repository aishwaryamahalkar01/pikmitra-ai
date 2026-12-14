import 'package:flutter/material.dart';

import '../theme.dart';
import 'detection_screen.dart';
import 'farm_profile_screen.dart';
import 'home_tab.dart';
import 'profile_screen.dart';
import 'schemes_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  static const _pages = <Widget>[
    HomeTab(),
    FarmProfileScreen(),
    SchemesScreen(),
    ProfileScreen(),
  ];

  Widget _item(int i, IconData icon, IconData activeIcon, String label) {
    final active = _index == i;
    final color = active ? AppColors.olive700 : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _index = i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(active ? activeIcon : icon, color: color),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 11, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.olive700,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const DetectionScreen()));
        },
        child: const Icon(Icons.eco),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        height: 70,
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            _item(0, Icons.home_outlined, Icons.home, 'Home'),
            _item(1, Icons.agriculture_outlined, Icons.agriculture, 'Farm'),
            const SizedBox(width: 64),
            _item(
              2,
              Icons.account_balance_outlined,
              Icons.account_balance,
              'Schemes',
            ),
            _item(3, Icons.person_outline, Icons.person, 'Profile'),
          ],
        ),
      ),
    );
  }
}
