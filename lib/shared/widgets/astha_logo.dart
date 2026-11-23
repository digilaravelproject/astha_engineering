import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_assets.dart';

class AsthaLogo extends StatelessWidget {
  final double size;
  final bool isDark;

  const AsthaLogo({super.key, this.size = 56, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.logoTransparent,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
