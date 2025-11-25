import 'package:flutter/material.dart';
import 'app_theme.dart';

class ImagePickerField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final VoidCallback? onPick;
  final VoidCallback? onClear;
  final bool enabled;

  const ImagePickerField({
    super.key,
    required this.controller,
    required this.label,
    this.onPick,
    this.onClear,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onPick : null,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: ShapeDecoration(
          color: Colors.white.withAlpha((0.7 * 255).toInt()),
          shape: _DashedRectBorder(
            color: AppColors.textPrimary,
            strokeWidth: 1.5,
            gap: 6,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.cloud_upload_outlined, color: Colors.blueAccent, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                controller.text.isEmpty ? 'Tap to select $label' : controller.text,
                style: TextStyle(
                  color: controller.text.isEmpty ? Colors.black54 : Colors.black87,
                  fontStyle: controller.text.isEmpty ? FontStyle.italic : FontStyle.normal,
                  fontSize: 15,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (controller.text.isNotEmpty && enabled)
              IconButton(
                icon: const Icon(Icons.close, color: Colors.redAccent, size: 20),
                onPressed: onClear,
              ),
          ],
        ),
      ),
    );
  }
}

// Copy lại class _DashedRectBorder từ add_book_modal.dart vào đây
class _DashedRectBorder extends ShapeBorder {
  final Color color;
  final double strokeWidth;
  final double gap;

  const _DashedRectBorder({
    this.color =  AppColors.textPrimary,
    this.strokeWidth = 1.5,
    this.gap = 5,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  ShapeBorder scale(double t) => this;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)));
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    final Path path = Path()..addRRect(rrect);

    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double len = gap;
        if (draw) {
          canvas.drawPath(
            metric.extractPath(distance, distance + len),
            paint,
          );
        }
        distance += len;
        draw = !draw;
      }
    }
  }

  @override
  ShapeBorder lerpFrom(ShapeBorder? a, double t) => this;

  @override
  ShapeBorder lerpTo(ShapeBorder? b, double t) => this;
}