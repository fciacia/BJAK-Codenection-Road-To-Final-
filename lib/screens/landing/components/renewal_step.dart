import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class RenewalStep extends StatelessWidget {
  final int number;
  final IconData icon;
  final String title;
  final bool isLast;
  final bool isWide;

  const RenewalStep({
    super.key,
    required this.number,
    required this.icon,
    required this.title,
    required this.isLast,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(icon, color: Colors.white, size: 32),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!isLast && isWide)
            Container(
              width: 48,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),
                  Container(
                    height: 2,
                    color: AppColors.purpleLight,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
