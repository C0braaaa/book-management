import 'package:flutter/material.dart';
import 'app_theme.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.prefixIcon,
    this.hintText,
    this.labelText,
    this.borderRadius = const BorderRadius.all(Radius.circular(12.0)),
    this.textInputAction,
    this.validator,
    this.enabled,
    this.keyboardType,
    this.maxLines,
  });

  final TextEditingController? controller;
  final Icon? prefixIcon;
  final String? hintText;
  final String? labelText;
  final BorderRadius borderRadius;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final bool? enabled;
  final TextInputType? keyboardType;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.transparent, // Nền trong suốt
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppColors.textPrimary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppColors.textPrimary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppColors.textSecondary, width: 2),
        ),
        prefixIcon: prefixIcon,
        prefixIconConstraints: const BoxConstraints(minWidth: 40.0),
        hintText: hintText,
        labelText: labelText,
        hintStyle: const TextStyle(color: AppColors.hint),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
      ),
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      textInputAction: textInputAction,
    );
  }
}