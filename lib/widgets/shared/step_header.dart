import 'package:flutter/material.dart';

class StepHeader extends StatelessWidget {
  final String title;
  final int? step;
  final int? totalSteps;
  final double? progress; // 0..1 alternative
  const StepHeader({super.key, required this.title, this.step, this.totalSteps, this.progress});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(title, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
        ),
        if (progress != null) ...[
          SizedBox(
            width: 260,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 8),
                Text('${((progress!)*100).round()}%', style: textTheme.bodySmall),
              ],
            ),
          ),
        ] else if (step != null && totalSteps != null) ...[
          Text('Step $step of $totalSteps', style: textTheme.bodyMedium),
        ]
      ],
    );
  }
}


