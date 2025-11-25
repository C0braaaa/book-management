import 'package:flutter/material.dart';
import 'app_theme.dart';

class FindHeader extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const FindHeader({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Container(
          height: 48,
          color: AppColors.textPrimary,
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    style: const TextStyle(color: AppColors.textBlack),
                    decoration: const InputDecoration(
                      hintText: 'Search book by title...',
                      hintStyle: TextStyle(color: AppColors.hintBlack),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isCollapsed: true,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.backgroundGradient,
                  ),
                  child: const Icon(Icons.search, color: AppColors.textPrimary, size: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}