import 'package:flutter/material.dart';
import 'app_theme.dart';

class GradientLogoText extends StatelessWidget {
  final String text;
  final double fontSize;

  const GradientLogoText({
    super.key,
    required this.text,
    this.fontSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => AppColors.backgroundGradient.createShader(bounds),
          child: Icon(
            Icons.book,
            color: Colors.white,
            size: fontSize * 1.2,
          ),
        ),
        const SizedBox(width: 8),
        ShaderMask(
          shaderCallback: (bounds) => AppColors.backgroundGradient.createShader(bounds),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
} 