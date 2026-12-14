import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import 'scheme_detail_screen.dart';

class Scheme {
  final String title;
  final String tagline;
  final IconData icon;
  final String about;
  final List<String> eligibility;
  final List<String> howToApply;
  final String portal;

  const Scheme({
    required this.title,
    required this.tagline,
    required this.icon,
    required this.about,
    required this.eligibility,
    required this.howToApply,
    required this.portal,
  });
}

const List<Scheme> schemes = [
  Scheme(
    title: 'PM-KISAN',
    tagline: 'Income support of ₹6,000 per year',
    icon: Icons.savings_outlined,
    about:
        'Pradhan Mantri Kisan Samman Nidhi gives eligible farmer families '
        '₹6,000 per year in three instalments of ₹2,000 each, sent directly '
        'to the bank account.',
    eligibility: [
      'Farmer families with cultivable land, as recorded in land records.',
      'Some groups are excluded, for example income-tax payers.',
      'Bank account linked with Aadhaar and completed e-KYC.',
    ],
    howToApply: [
      'Register on the PM-KISAN portal or at a Common Service Centre (CSC).',
      'Keep your land records, Aadhaar and bank details ready.',
      'Complete e-KYC and check your status on the portal.',
    ],
    portal: 'pmkisan.gov.in',
  ),
  Scheme(
    title: 'Pradhan Mantri Fasal Bima Yojana',
    tagline: 'Crop insurance',
    icon: Icons.shield_outlined,
    about:
        'A crop insurance scheme that helps protect farmers against crop '
        'loss, for example from natural calamities, pests and diseases.',
    eligibility: [
      'Farmers growing notified crops in notified areas.',
      'Rules, premiums and last dates differ by crop and season.',
    ],
    howToApply: [
      'Enrol through your bank, a CSC or the official portal before the '
          'last date for your crop and season.',
      'Ask your bank or agriculture office for the current dates and rates.',
    ],
    portal: 'pmfby.gov.in',
  ),
  Scheme(
    title: 'Soil Health Card',
    tagline: 'Soil testing support',
    icon: Icons.science_outlined,
    about:
        'A soil health card tells you the nutrient status of your soil and '
        'recommends the right amount of fertiliser for your crop.',
    eligibility: [
      'Open to farmers. Ask your local agriculture office how to submit '
          'a soil sample.',
    ],
    howToApply: [
      'Contact your local agriculture office or KVK to get your soil tested.',
      'Use the recommendations on the card when you plan fertiliser.',
    ],
    portal: 'Your local agriculture office or KVK',
  ),
];

class SchemesScreen extends StatelessWidget {
  const SchemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Government Schemes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ScreenBanner(
            icon: Icons.account_balance,
            title: 'Schemes for farmers',
            subtitle: 'Support you may be eligible for',
          ),
          const SizedBox(height: 16),
          for (final s in schemes)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SchemeDetailScreen(scheme: s),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.olive100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(s.icon, color: AppColors.olive700),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            s.tagline,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.muted),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          const Text(
            'These are short summaries. Rules, amounts and dates can change, '
            'so always check the official portal or your agriculture office.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
