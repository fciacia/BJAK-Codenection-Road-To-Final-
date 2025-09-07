import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import 'package:go_router/go_router.dart';

class NavBar extends StatelessWidget {
  const NavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // BJAK Logo
          Text(
            'BJAK Sure',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              fontSize: 28,
            ),
          ),
          const Spacer(),
          // Navigation Links
          if (MediaQuery.of(context).size.width > 700)
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: () => context.go('/compare'),
                  child: Text('Compare', style: TextStyle(color: AppColors.primary)),
                ),
                TextButton(
                  onPressed: () => context.go('/renewal'),
                  child: Text('Renewal', style: TextStyle(color: AppColors.primary)),
                ),
                TextButton(
                  onPressed: () => context.go('/dashboard'),
                  child: Text('Dashboard', style: TextStyle(color: AppColors.primary)),
                ),
              ],
            )
          else
            PopupMenuButton<String>(
              icon: Icon(Icons.menu, color: AppColors.primary),
              itemBuilder: (context) => [
                const PopupMenuItem(value: '/compare', child: Text('Compare')),
                const PopupMenuItem(value: '/renewal', child: Text('Renewal')),
                const PopupMenuItem(value: '/dashboard', child: Text('Dashboard')),
              ],
              onSelected: (value) => context.go(value),
            ),
        ],
      ),
    );
  }
}
