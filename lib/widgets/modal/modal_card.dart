import 'package:flutter/material.dart';

class ModalCard extends StatelessWidget {
  final Widget? header;
  final Widget child;
  final Widget? footer;
  const ModalCard({super.key, this.header, required this.child, this.footer});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null) ...[
              header!,
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
            ],
            child,
            if (footer != null) ...[
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 16),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}


