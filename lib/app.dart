import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'router/app_router.dart';

class InsuranceApp extends ConsumerWidget {
  const InsuranceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final theme = buildAppTheme();
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Codenection Insurance',
      theme: theme,
      routerConfig: router,
    );
  }
}


