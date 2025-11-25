import 'package:flutter/material.dart';
import 'app_theme.dart';

class AppElevatedButton extends StatelessWidget {
  const AppElevatedButton({
    super.key,
    this.onPressed,
    this.height = 52.0,
    this.color = AppColors.primary,
    this.borderColor = AppColors.primary,
    required this.text,
    this.textColor = Colors.white,
    this.borderRadius = const BorderRadius.all(Radius.circular(16.0)),
    this.padding = const EdgeInsets.symmetric(horizontal: 20.0),
    this.gradient,
    this.isDashed = false, SizedBox? child,
  });

  const AppElevatedButton.outline({
    super.key,
    this.onPressed,
    this.height = 52.0,
    this.color = Colors.white,
    this.borderColor = AppColors.primary,
    required this.text,
    this.textColor = AppColors.primary,
    this.borderRadius = const BorderRadius.all(Radius.circular(16.0)),
    this.padding = const EdgeInsets.symmetric(horizontal: 20.0),
    this.gradient,
    this.isDashed = false,
  });

  const AppElevatedButton.gradientOutline({
    super.key,
    this.onPressed,
    this.height = 52.0,
    this.color = Colors.transparent,
    this.borderColor = Colors.white,
    required this.text,
    this.textColor = Colors.white,
    this.borderRadius = const BorderRadius.all(Radius.circular(16.0)),
    this.padding = const EdgeInsets.symmetric(horizontal: 20.0),
    this.gradient = AppColors.buttonGradient,
    this.isDashed = true,
  });

  final Function()? onPressed;
  final double height;
  final Color color;
  final Color borderColor;
  final String text;
  final Color textColor;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final bool isDashed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: borderRadius,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: gradient == null ? color : null,
            gradient: gradient,
            borderRadius: borderRadius,
            border: isDashed
                ? Border.all(
                    color: borderColor,
                    width: 2,
                  )
                : Border.all(
                    color: borderColor,
                    width: 1.2,
                  ),
          ),
          child: Padding(
            padding: padding,
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
