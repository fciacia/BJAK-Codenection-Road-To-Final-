import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/validation/car_plate_validator.dart';

class CarPlateInput extends StatefulWidget {
  final void Function(String, PlateValidationResult)? onValidated;
  final String? initialValue;
  final String? hint;
  final bool autofocus;

  const CarPlateInput({
    super.key,
    this.onValidated,
    this.initialValue,
    this.hint,
    this.autofocus = false,
  });

  @override
  State<CarPlateInput> createState() => _CarPlateInputState();
}

class _CarPlateInputState extends State<CarPlateInput> {
  late TextEditingController _controller;
  PlateValidationResult? _validationResult;
  
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    if (widget.initialValue != null) {
      _validatePlate(widget.initialValue!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validatePlate(String value) {
    final result = CarPlateValidator.validate(value);
    setState(() {
      _validationResult = result;
    });
    widget.onValidated?.call(value, result);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _controller,
          textCapitalization: TextCapitalization.characters,
          autofocus: widget.autofocus,
          decoration: InputDecoration(
            hintText: widget.hint ?? 'Enter vehicle plate number',
            errorText: _validationResult != null && !_validationResult!.isValid
                ? _validationResult!.message
                : null,
            helperText: _validationResult?.isValid == true 
                ? '${_validationResult!.state ?? ''} ${_validationResult!.message ?? ''}'
                : null,
            helperStyle: TextStyle(
              color: _validationResult?.type == 'special' 
                  ? Colors.purple 
                  : Colors.green,
            ),
          ),
          onChanged: _validatePlate,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\s]')),
            TextInputFormatter.withFunction((oldValue, newValue) {
              // Convert to uppercase
              return TextEditingValue(
                text: newValue.text.toUpperCase(),
                selection: newValue.selection,
              );
            }),
          ],
        ),
      ],
    );
  }
}
