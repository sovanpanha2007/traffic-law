import 'package:flutter/material.dart';

import '../theme/theme.dart';

// Shows an asset image. A missing or wrong path shows an icon instead of crashing.
class AssetImageBox extends StatelessWidget {
  const AssetImageBox({super.key, required this.path, this.height = 120});

  final String path;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image not found: $path');
        return SizedBox(
          height: height,
          child: const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 40,
              color: AppTheme.textSub,
            ),
          ),
        );
      },
    );
  }
}
