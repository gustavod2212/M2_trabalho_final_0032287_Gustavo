
import 'dart:io';

import 'package:flutter/material.dart';

class CapsuleImage extends StatelessWidget {
  final String imagePath;
  final double height;
  final double width;
  final BoxFit fit;

  const CapsuleImage({
    super.key,
    required this.imagePath,
    this.height = 180,
    this.width = double.infinity,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return Image.file(
      File(imagePath),
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: width,
          color: const Color(0xFF1A1F2D),
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: Color(0xFFD6B46A),
            size: 40,
          ),
        );
      },
    );
  }
}
