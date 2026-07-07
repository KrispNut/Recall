import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class reuseableGradientContainer extends StatelessWidget {
  const reuseableGradientContainer({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            AppColors.primary.withOpacity(0.65),
            AppColors.secondary.withOpacity(0.25),
          ],
        ),
      ),
      child: child,
    );
  }
}
