import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

/// Guided app logo widget
class GuidedLogo extends StatelessWidget {
  final double size;
  final Color? color;

  const GuidedLogo({
    Key? key,
    this.size = 80,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final logoColor = color ?? AppColors.primaryBlue;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: logoColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: logoColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          'G',
          style: TextStyle(
            fontSize: size * 0.6,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
            fontFamily: AppConstants.appName,
          ),
        ),
      ),
    );
  }
}
