import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        border: Border(top: BorderSide(color: AppColors.purpleLight)),
      ),
      child: Wrap(
        spacing: 48,
        runSpacing: 32,
        alignment: WrapAlignment.center,
        children: [
          // Company Info
          SizedBox(
            width: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BJAK Sure',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your trusted partner for car insurance in Malaysia. Simple, fast, and reliable coverage for your vehicle.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          // Quick Links
          SizedBox(
            width: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Links',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.go('/renewal'),
                  child: const Text('Renewal'),
                ),
                TextButton(
                  onPressed: () => context.go('/dashboard'),
                  child: const Text('Dashboard'),
                ),
                TextButton(
                  onPressed: () => context.go('/support'),
                  child: const Text('Support'),
                ),
                TextButton(
                  onPressed: () => context.go('/support'),
                  child: const Text('Contact'),
                ),
              ],
            ),
          ),
          // Legal Links
          SizedBox(
            width: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Legal',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {},
                  child: const Text('Terms & Conditions'),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('Privacy Policy'),
                ),
              ],
            ),
          ),
          // Social Links
          SizedBox(
            width: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Follow Us',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.facebook_rounded),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.messenger_rounded),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.chat_rounded),
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
