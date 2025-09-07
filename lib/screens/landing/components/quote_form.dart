import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import '../../../services/validation/car_validation_models.dart';
import '../../../services/validation/car_validation_service.dart';
import '../../../widgets/forms/validated_car_input.dart';
import '../../../widgets/shared/buttons.dart';
import '../../renewal/renewal_options.dart';

class QuoteForm extends StatefulWidget {
  final VoidCallback onClose;

  const QuoteForm({
    super.key,
    required this.onClose,
  });

  @override
  State<QuoteForm> createState() => _QuoteFormState();
}

class _QuoteFormState extends State<QuoteForm> {
  final GlobalKey<FormState> _quoteFormKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _icCtrl = TextEditingController();
  final TextEditingController _plateCtrl = TextEditingController();
  final TextEditingController _postcodeCtrl = TextEditingController();
  final TextEditingController _brandCtrl = TextEditingController();
  final TextEditingController _modelCtrl = TextEditingController();

  // Validation states
  ValidationStatus _plateStatus = ValidationStatus.invalid;
  String? _plateError;
  String? _plateSuggestion;

  ValidationStatus _brandStatus = ValidationStatus.invalid;
  String? _brandError;
  String? _brandSuggestion;

  ValidationStatus _modelStatus = ValidationStatus.invalid;
  String? _modelError;
  String? _modelSuggestion;

  @override
  void initState() {
    super.initState();
    CarValidationService.initialize();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _icCtrl.dispose();
    _plateCtrl.dispose();
    _postcodeCtrl.dispose();
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  void _validatePlate(String value) {
    final result = CarValidationService.validatePlate(value);
    setState(() {
      _plateStatus = result.status;
      _plateError = result.message;
      _plateSuggestion = result.suggestion;
    });
  }

  void _validateBrand(String value) {
    final result = CarValidationService.validateBrand(value);
    setState(() {
      _brandStatus = result.status;
      _brandError = result.message;
      _brandSuggestion = result.suggestion;
      // Clear model if brand changes
      if (!result.isValid) {
        _modelCtrl.clear();
        _modelStatus = ValidationStatus.invalid;
        _modelError = null;
        _modelSuggestion = null;
      }
    });
  }

  void _validateModel(String value) {
    final result = CarValidationService.validateModel(_brandCtrl.text, value);
    setState(() {
      _modelStatus = result.status;
      _modelError = result.message;
      _modelSuggestion = result.suggestion;
    });
  }

  void _onSubmit() {
    if ((_quoteFormKey.currentState?.validate() ?? false) &&
        _plateStatus == ValidationStatus.valid &&
        _brandStatus == ValidationStatus.valid &&
        _modelStatus == ValidationStatus.valid) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => RenewalOptionsScreen(
            formData: {
              'name': _nameCtrl.text,
              'ic': _icCtrl.text,
              'plate': _plateCtrl.text,
              'postcode': _postcodeCtrl.text,
              'vehicleMake': '${_brandCtrl.text} ${_modelCtrl.text}',
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _quoteFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Get Your Renewal Quote',
                      style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Name', hintText: 'Full name'),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Required' : null,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _icCtrl,
                            decoration: const InputDecoration(
                                labelText: 'IC/Passport No.',
                                hintText: 'e.g., 900101-14-XXXX'),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Required' : null,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                          ),
                          const SizedBox(height: 16),
                          ValidatedCarInput(
                            label: 'Plate Number',
                            value: _plateCtrl.text,
                            onChanged: (value) {
                              setState(() {
                                _plateCtrl.text = value;
                                _validatePlate(value);
                              });
                            },
                            status: _plateStatus,
                            errorText: _plateError,
                            suggestion: _plateSuggestion,
                            onSuggestionAccepted: _plateSuggestion != null
                                ? () {
                                    setState(() {
                                      _plateCtrl.text = _plateSuggestion!;
                                      _validatePlate(_plateSuggestion!);
                                    });
                                  }
                                : null,
                            textCapitalization: TextCapitalization.characters,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _postcodeCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                                labelText: 'Postcode', hintText: 'e.g., 50450'),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Required' : null,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                          ),
                          const SizedBox(height: 16),
                          ValidatedCarInput(
                            label: 'Car Brand',
                            value: _brandCtrl.text,
                            onChanged: (value) {
                              setState(() {
                                _brandCtrl.text = value;
                                _validateBrand(value);
                              });
                            },
                            status: _brandStatus,
                            errorText: _brandError,
                            suggestion: _brandSuggestion,
                            onSuggestionAccepted: _brandSuggestion != null
                                ? () {
                                    setState(() {
                                      _brandCtrl.text = _brandSuggestion!;
                                      _validateBrand(_brandSuggestion!);
                                    });
                                  }
                                : null,
                          ),
                          const SizedBox(height: 16),
                          ValidatedCarInput(
                            label: 'Car Model',
                            value: _modelCtrl.text,
                            onChanged: (value) {
                              setState(() {
                                _modelCtrl.text = value;
                                _validateModel(value);
                              });
                            },
                            status: _modelStatus,
                            errorText: _modelError,
                            suggestion: _modelSuggestion,
                            onSuggestionAccepted: _modelSuggestion != null
                                ? () {
                                    setState(() {
                                      _modelCtrl.text = _modelSuggestion!;
                                      _validateModel(_modelSuggestion!);
                                    });
                                  }
                                : null,
                          ),
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                      color: Colors.grey.withOpacity(0.3),
                                      width: 1),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                  foregroundColor: Colors.black,
                                ),
                                onPressed: widget.onClose,
                                child: const Text('Cancel'),
                              ),
                              const SizedBox(width: 16),
                              PrimaryButton(
                                label: 'View Quotes',
                                onPressed: _onSubmit,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
