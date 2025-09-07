import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/layout/app_scaffold.dart';
import '../../theme/app_colors.dart';
import 'components/nav_bar.dart';
import 'components/quote_form.dart';
import 'components/trust_feature.dart';
import 'components/renewal_step.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  bool _showQuoteForm = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToForm() {
    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        550, // Scroll to position where the form should be visible
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          const NavBar(),
          // Hero Section with centered content
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24.0, 250.0, 24.0, 100.0),
            child: Center(
              child: SizedBox(
                width: 1000,
                child: Column(
                  children: [
                    const Text(
                      'Smart Insurance. Simple. Secure',
                      style: TextStyle(
                        fontSize: 65,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'BJAK Sure helps you manage your car insurance efficiently, delivering the best value and data-driven insights for the right coverage.',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.black54,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 50),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _showQuoteForm = true);
                        _scrollToForm();
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Get a Quote',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_showQuoteForm)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Center(
                child: SizedBox(
                  width: 800,
                  child: QuoteForm(
                    onClose: () => setState(() => _showQuoteForm = false),
                  ),
                ),
              ),
            ),
          // Features Section
          Container(
            color: Colors.grey[50],
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 150.0),
            child: Center(
              child: SizedBox(
                width: 1200,
                child: Column(
                  children: [
                    Text(
                      'Latest advanced technologies to ensure everything you need',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 32,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Maximize your insurance protection and security with our AI-driven car insurance management system.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.black54,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 64),
                    LayoutBuilder(
                      builder: (context, c) {
                        final isWide = c.maxWidth >= 900;
                        return GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: isWide ? 2 : 1,
                          crossAxisSpacing: 24,
                          mainAxisSpacing: 24,
                          childAspectRatio: isWide ? 2.2 : 1.8,
                          children: const [
                            TrustFeature(
                              icon: Icons.price_check_rounded,
                              title: 'Lowest Price Guarantee',
                              description: 'Compare and get the best insurance rates',
                            ),
                            TrustFeature(
                              icon: Icons.verified_user_rounded,
                              title: 'Trusted Insurance Partners',
                              description: 'Work with leading Malaysian insurers',
                            ),
                            TrustFeature(
                              icon: Icons.security_rounded,
                              title: 'Secure Online Payment',
                              description: 'Safe and encrypted transaction process',
                            ),
                            TrustFeature(
                              icon: Icons.rocket_launch_rounded,
                              title: 'Instant Policy Issuance',
                              description: 'Get your policy immediately after payment',
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Renewal Process
          Container(
            padding: const EdgeInsets.symmetric(vertical: 64.0, horizontal: 24.0),
            child: Center(
              child: SizedBox(
                width: 1200,
                child: Column(
                  children: [
                    Text(
                      'Easy Renewal Process',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    Container(
                      padding: const EdgeInsets.all(48),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          RenewalStep(
                            number: 1,
                            icon: Icons.directions_car_rounded,
                            title: 'Enter Vehicle Info',
                            isLast: false,
                            isWide: true,
                          ),
                          RenewalStep(
                            number: 2,
                            icon: Icons.compare_rounded,
                            title: 'Compare & Select Coverage',
                            isLast: false,
                            isWide: true,
                          ),
                          RenewalStep(
                            number: 3,
                            icon: Icons.payments_rounded,
                            title: 'Pay & Get Policy Instantly',
                            isLast: true,
                            isWide: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Footer
          Container(
            padding: const EdgeInsets.symmetric(vertical: 64.0, horizontal: 24.0),
            child: Center(
              child: SizedBox(
                width: 1200,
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
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Your trusted partner for car insurance in Malaysia. Simple, fast, and reliable coverage for your vehicle.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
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
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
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
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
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
              ),
            ),
          ),
        ],
      ),
    ));
  }
}
