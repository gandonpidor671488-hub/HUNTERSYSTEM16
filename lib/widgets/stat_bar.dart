import 'package:flutter/material.dart';

import '../theme.dart';

/// Неоновая шкала с анимацией заполнения.
class NeonBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;

  const NeonBar({
    super.key,
    required this.value,
    this.color = SysColors.blue,
    this.height = 12,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: clamp01(value)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        return Container(
          height: height,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.35),
            border: Border.all(color: color.withOpacity(0.6), width: 1),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: v,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.55), color],
                  ),
                  boxShadow: [
                    BoxShadow(color: color.withOpacity(0.7), blurRadius: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Строка «подпись — значение — шкала».
class BarRow extends StatelessWidget {
  final String label;
  final String valueText;
  final double ratio;
  final Color color;

  const BarRow({
    super.key,
    required this.label,
    required this.valueText,
    required this.ratio,
    this.color = SysColors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: sysText(size: 13, color: color, bold: true)),
              Text(valueText, style: sysText(size: 13)),
            ],
          ),
          const SizedBox(height: 4),
          NeonBar(value: ratio, color: color),
        ],
      ),
    );
  }
}
