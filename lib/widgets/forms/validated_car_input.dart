import 'package:flutter/material.dart';
import '../../services/validation/car_validation_models.dart';

class ValidatedCarInput extends StatefulWidget {
  final String label;
  final String? value;
  final String? errorText;
  final String? suggestion;
  final ValidationStatus status;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSuggestionAccepted;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;

  const ValidatedCarInput({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.status,
    this.errorText,
    this.suggestion,
    this.onSuggestionAccepted,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.words,
  });

  @override
  State<ValidatedCarInput> createState() => _ValidatedCarInputState();
}

class _ValidatedCarInputState extends State<ValidatedCarInput> {
  bool _fieldTouched = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: TextEditingController(text: widget.value)..selection = TextSelection.fromPosition(
            TextPosition(offset: widget.value?.length ?? 0),
          ),
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: _fieldTouched && widget.status == ValidationStatus.invalid ? widget.errorText : null,
            suffixIcon: _fieldTouched ? _buildStatusIcon() : null,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onChanged: (value) {
            if (!_fieldTouched) {
              setState(() => _fieldTouched = true);
            }
            widget.onChanged(value);
          },
          keyboardType: widget.keyboardType,
          textCapitalization: widget.textCapitalization,
        ),
        if (_fieldTouched && widget.status == ValidationStatus.fixable && widget.suggestion != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: InkWell(
              onTap: widget.onSuggestionAccepted,
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    'Did you mean ${widget.suggestion}?',
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStatusIcon() {
    switch (widget.status) {
      case ValidationStatus.valid:
        return const Icon(Icons.check_circle, color: Colors.green);
      case ValidationStatus.fixable:
        return const Icon(Icons.warning, color: Colors.orange);
      case ValidationStatus.invalid:
        return const Icon(Icons.error, color: Colors.red);
    }
  }
}
