import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/shared/buttons.dart';

class RenewalOptionsScreen extends StatefulWidget {
  final Map<String, String> formData;
  
  const RenewalOptionsScreen({
    super.key,
    required this.formData,
  });

  @override
  State<RenewalOptionsScreen> createState() => _RenewalOptionsScreenState();
}

class _RenewalOptionsScreenState extends State<RenewalOptionsScreen> {
  String _selectedCoverage = 'comprehensive';
  final Set<String> _selectedAddons = {};
  String? _selectedProvider;
  bool _isLoading = false;

  // Mock insurance providers data
  final List<Map<String, dynamic>> _providers = [
    {
      'id': 'allianz',
      'name': 'Allianz Malaysia',
      'logo': 'assets/images/insurer_logos/allianz.png',
      'coverage': 'Comprehensive',
      'price': 1200.0,
      'highlight': 'Best Value',
      'rating': 4.8,
    },
    {
      'id': 'etiqa',
      'name': 'Etiqa General Insurance',
      'logo': 'assets/images/insurer_logos/etiqa.png',
      'coverage': 'Comprehensive',
      'price': 1350.0,
      'highlight': 'Most Popular',
      'rating': 4.6,
    },
    {
      'id': 'zurich',
      'name': 'Zurich General Insurance',
      'logo': 'assets/images/insurer_logos/zurich.png',
      'coverage': 'Comprehensive',
      'price': 1100.0,
      'highlight': 'Best Value',
      'rating': 4.7,
    },
    {
      'id': 'takaful',
      'name': 'Takaful Malaysia',
      'logo': 'assets/images/insurer_logos/takaful.png',
      'coverage': 'Comprehensive',
      'price': 1280.0,
      'highlight': null,
      'rating': 4.5,
    },
  ];

  // Add-on prices
  final Map<String, double> _addonPrices = {
    'windscreen': 150.0,
    'natural_disaster': 200.0,
    'personal_accident': 180.0,
    'road_tax': 100.0,
  };

  @override
  void initState() {
    super.initState();
    // Set default add-ons
    _selectedAddons.addAll(['windscreen', 'road_tax']);
  }

  double get _basePrice {
    switch (_selectedCoverage) {
      case 'comprehensive':
        return 1200.0;
      case 'third_party_fire_theft':
        return 800.0;
      case 'third_party_only':
        return 500.0;
      default:
        return 1200.0;
    }
  }

  double get _addonsTotal {
    return _selectedAddons.fold(0.0, (sum, addon) => sum + (_addonPrices[addon] ?? 0.0));
  }

  double get _totalPremium => _basePrice + _addonsTotal;

  void _toggleAddon(String addon) {
    setState(() {
      if (_selectedAddons.contains(addon)) {
        _selectedAddons.remove(addon);
      } else {
        _selectedAddons.add(addon);
      }
    });
  }

  void _selectProvider(String providerId) {
    setState(() {
      _selectedProvider = providerId;
    });
  }

  void _proceedToPayment() {
    if (_selectedProvider == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an insurance provider'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate processing
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _isLoading = false;
      });
      
      // Navigate to payment page (you can implement this later)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Redirecting to payment page...'),
          backgroundColor: AppColors.success,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Renewal Options'),
        backgroundColor: AppColors.backgroundWhite,
        foregroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Section
                  _buildHeader(textTheme),
                  const SizedBox(height: 24),
                  
                  // Policyholder Summary Card
                  _buildPolicyholderSummary(textTheme),
                  const SizedBox(height: 24),
                  
                  // Coverage Options
                  _buildCoverageOptions(textTheme),
                  const SizedBox(height: 24),
                  
                  // Add-ons Section
                  _buildAddonsSection(textTheme),
                  const SizedBox(height: 24),
                  
                  // Insurance Providers
                  _buildInsuranceProviders(textTheme),
                  const SizedBox(height: 100), // Space for sticky bottom card
                ],
              ),
            ),
          ),
        ],
      ),
      // Sticky Bottom Card spanning full width
      bottomNavigationBar: _buildPremiumSummary(textTheme),
    );
  }

  Widget _buildHeader(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Coverage & Insurer',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Review your details and choose your preferred plan.',
            style: textTheme.bodyLarge?.copyWith(
              color: AppColors.neutral,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyholderSummary(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.blueLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Policyholder & Vehicle Summary',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Name', widget.formData['name'] ?? ''),
          _buildSummaryRow('IC/Passport', widget.formData['ic'] ?? ''),
          _buildSummaryRow('Contact', widget.formData['contact'] ?? ''),
          _buildSummaryRow('Vehicle Plate', widget.formData['plate'] ?? ''),
          _buildSummaryRow('Vehicle Make', widget.formData['vehicleMake'] ?? ''),
          _buildSummaryRow('Vehicle Year', widget.formData['year'] ?? ''),
          _buildSummaryRow('Postcode', widget.formData['postcode'] ?? ''),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.neutral,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'Not provided',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoverageOptions(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Coverage Options',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildCoverageOption(
            'comprehensive',
            'Comprehensive Insurance',
            'Full coverage including own damage, third party, and theft',
            'RM 1,200/year',
          ),
          const SizedBox(height: 12),
          _buildCoverageOption(
            'third_party_fire_theft',
            'Third Party Fire & Theft',
            'Covers third party damage, fire, and theft',
            'RM 800/year',
          ),
          const SizedBox(height: 12),
          _buildCoverageOption(
            'third_party_only',
            'Third Party Only',
            'Basic third party liability coverage',
            'RM 500/year',
          ),
        ],
      ),
    );
  }

  Widget _buildCoverageOption(String value, String title, String description, String price) {
    final isSelected = _selectedCoverage == value;
    
    return InkWell(
      onTap: () => setState(() => _selectedCoverage = value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blueLight : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.neutral.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              groupValue: _selectedCoverage,
              onChanged: (newValue) => setState(() => _selectedCoverage = newValue!),
              activeColor: AppColors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: AppColors.neutral,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddonsSection(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Additional Coverage (Add-ons)',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildAddonOption(
            'windscreen',
            'Windscreen Coverage',
            'Covers windscreen damage and replacement',
            'RM 150/year',
          ),
          _buildAddonOption(
            'natural_disaster',
            'Natural Disaster Coverage',
            'Flood, storm, and landslide protection',
            'RM 200/year',
          ),
          _buildAddonOption(
            'personal_accident',
            'Personal Accident Coverage',
            'Additional personal accident benefits',
            'RM 180/year',
          ),
          _buildAddonOption(
            'road_tax',
            'Road Tax Renewal',
            'Automatic road tax renewal service',
            'RM 100/year',
          ),
        ],
      ),
    );
  }

  Widget _buildAddonOption(String value, String title, String description, String price) {
    final isSelected = _selectedAddons.contains(value);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: CheckboxListTile(
        value: isSelected,
        onChanged: (_) => _toggleAddon(value),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                color: AppColors.neutral,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontSize: 14,
              ),
            ),
          ],
        ),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: AppColors.primary,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildInsuranceProviders(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Insurance Providers',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          ..._providers.map((provider) => _buildProviderCard(provider)),
        ],
      ),
    );
  }

  Widget _buildProviderCard(Map<String, dynamic> provider) {
    final isSelected = _selectedProvider == provider['id'];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.blueLight : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.neutral.withValues(alpha: 0.3),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Provider Logo
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.neutral.withValues(alpha: 0.2)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    provider['logo'],
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.account_balance,
                        size: 30,
                        color: AppColors.neutral,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      provider['coverage'],
                      style: TextStyle(
                        color: AppColors.neutral,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${provider['rating']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'RM ${provider['price'].toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: AppColors.primary,
                    ),
                  ),
                  const Text(
                    'per year',
                    style: TextStyle(
                      color: AppColors.neutral,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (provider['highlight'] != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: provider['highlight'] == 'Best Value' 
                      ? AppColors.accent 
                      : AppColors.secondary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  provider['highlight'],
                  style: TextStyle(
                    color: provider['highlight'] == 'Best Value' 
                        ? AppColors.primary 
                        : Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: isSelected ? 'Selected' : 'Select This Plan',
              onPressed: () => _selectProvider(provider['id']),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumSummary(TextTheme textTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Premium Breakdown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Base Premium:',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.neutral,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'RM ${_basePrice.toStringAsFixed(0)}',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add-ons:',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.neutral,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'RM ${_addonsTotal.toStringAsFixed(0)}',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Premium:',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontSize: 20,
                  ),
                ),
                Text(
                  'RM ${_totalPremium.toStringAsFixed(0)}',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    fontSize: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: PrimaryButton(
                label: 'Next → Payment',
                onPressed: _isLoading ? () {} : _proceedToPayment,
                isLoading: _isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
