import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';

class Skeleton extends StatelessWidget {
  final double height;
  final double? width;
  final BorderRadius? radius;

  const Skeleton({super.key, required this.height, this.width, this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: radius ?? AppRadii.lgR,
      ),
    );
  }
}
