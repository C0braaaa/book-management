import 'package:flutter/material.dart';
import 'app_theme.dart';

class AppTextFieldPassword extends StatefulWidget {
  const AppTextFieldPassword({
    super.key,
    this.controller,
    this.onChanged,
    this.prefixIcon = const Icon(Icons.password, color: AppColors.primary),
    this.hintText,
    this.labelText,
    this.borderRadius = const BorderRadius.all(Radius.circular(12.0)),
    this.textInputAction,
    this.onFieldSubmitted,
    this.validator,
  });

  final TextEditingController? controller;
  final Function(String)? onChanged;
  final Icon prefixIcon;
  final String? hintText;
  final String? labelText;
  final BorderRadius borderRadius;
  final TextInputAction? textInputAction;
  final Function(String)? onFieldSubmitted;
  final FormFieldValidator<String>? validator;

  @override
  State<AppTextFieldPassword> createState() => _AppTextFieldPasswordState();
}

class _AppTextFieldPasswordState extends State<AppTextFieldPassword> {
  bool showPassword = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      onChanged: widget.onChanged,
      textAlignVertical: const TextAlignVertical(y: 0.0),
      obscureText: !showPassword,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.transparent, // Nền trong suốt
        border: OutlineInputBorder(
          borderRadius: widget.borderRadius,
          borderSide: const BorderSide(color: AppColors.textPrimary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: widget.borderRadius,
          borderSide: const BorderSide(color: AppColors.textPrimary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: widget.borderRadius,
          borderSide: const BorderSide(color: AppColors.textSecondary, width: 2),
        ),
        prefixIcon: Icon(
          widget.prefixIcon.icon,
          color: AppColors.textPrimary,
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 40.0),
        hintText: widget.hintText,
        labelText: widget.labelText,
        hintStyle: const TextStyle(color: AppColors.hint),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        suffixIcon: GestureDetector(
          onTap: () => setState(() => showPassword = !showPassword),
          child: Icon(
            showPassword ? Icons.remove_red_eye : Icons.remove_red_eye_outlined,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
    );
  }
}