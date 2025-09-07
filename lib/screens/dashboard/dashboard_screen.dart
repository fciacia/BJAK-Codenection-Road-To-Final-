import 'package:flutter/material.dart';
import '../../widgets/layout/app_scaffold.dart';
import '../../widgets/modal/modal_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      child: ModalCard(
        header: Row(
          children: [
            Text('Dashboard', style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
        child: const Text('Overview (mock)'),
      ),
    );
  }
}


