import 'package:flutter/material.dart';
import '../../widgets/layout/app_scaffold.dart';
import '../../widgets/modal/modal_card.dart';
import '../../widgets/shared/buttons.dart';
import '../../services/mock_api.dart';
import '../../services/models.dart';
import 'package:go_router/go_router.dart';

class CompareScreen extends StatefulWidget {
  final String plate;
  final String ic;
  const CompareScreen({super.key, required this.plate, required this.ic});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late Future<List<Insurer>> _future;
  String? _coverageFilter;
  String? _insurerFilter;

  @override
  void initState() {
    super.initState();
    _future = MockApi.fetchInsurers();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppScaffold(
      child: ModalCard(
        header: Row(
          children: [
            Expanded(child: Text('Compare Plans', style: textTheme.titleLarge)),
            TextButton(onPressed: () => context.go('/'), child: const Text('Edit details')),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(spacing: 12, runSpacing: 8, children: [
              DropdownButton<String>(
                value: _coverageFilter,
                hint: const Text('Coverage Type'),
                items: const [DropdownMenuItem(value: 'Comprehensive', child: Text('Comprehensive')), DropdownMenuItem(value: 'Third Party', child: Text('Third Party'))],
                onChanged: (v){ setState((){_coverageFilter=v;}); },
              ),
              FutureBuilder<List<Insurer>>(
                future: _future,
                builder: (context, snapshot) {
                  final insurers = snapshot.data ?? [];
                  return DropdownButton<String>(
                    value: _insurerFilter,
                    hint: const Text('Insurer'),
                    items: [for(final i in insurers) DropdownMenuItem(value: i.name, child: Text(i.name))],
                    onChanged: (v){ setState((){_insurerFilter=v;}); },
                  );
                },
              ),
            ]),
            const SizedBox(height: 16),
            FutureBuilder<List<Insurer>>(
              future: _future,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
                }
                var insurers = snapshot.data!;
                final plans = <Plan>[];
                for (final ins in insurers) {
                  if (_insurerFilter!=null && ins.name!=_insurerFilter) continue;
                  plans.addAll(ins.plans.where((p) => _coverageFilter==null || p.coverageType==_coverageFilter));
                }

                return LayoutBuilder(
                  builder: (context, c) {
                    final isMobile = c.maxWidth <= 600;
                    final crossAxisCount = c.maxWidth >= 1024 ? 3 : (c.maxWidth >= 600 ? 2 : 1);
                    return GridView.builder(
                      shrinkWrap: true,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: isMobile ? 1.2 : 1.8,
                        crossAxisSpacing: 12, mainAxisSpacing: 12,
                      ),
                      itemCount: plans.length,
                      itemBuilder: (context, index) {
                        final p = plans[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(spacing: 6, children: [for(final t in p.tags) Chip(label: Text(t))]),
                                Text(p.name, style: textTheme.titleMedium),
                                const SizedBox(height: 8),
                                Text(p.coverageType, style: textTheme.bodySmall),
                                const Spacer(),
                                Text('RM ${p.pricePerYear.toStringAsFixed(0)}/year', style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                PrimaryButton(label: 'Renew', onPressed: (){ context.go('/renewal?planId='+Uri.encodeComponent(p.id)); }),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}


