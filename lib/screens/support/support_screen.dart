import 'package:flutter/material.dart';
import '../../widgets/layout/app_scaffold.dart';
import '../../widgets/modal/modal_card.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      child: ModalCard(
        header: Row(
          children: [
            Text('Support & FAQ', style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
        child: const Text('FAQ and Contact (mock)'),
      ),
    );
  }
}


