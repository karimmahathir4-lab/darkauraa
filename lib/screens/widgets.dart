import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme.dart';

class AuraCard extends StatelessWidget {
  const AuraCard(
      {required this.child,
      this.padding = const EdgeInsets.all(16),
      super.key});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xE61D1D20), Color(0xD9101012)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0x20FFFFFF)),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                    color: Color(0x30000000),
                    blurRadius: 28,
                    offset: Offset(0, 12)),
              ],
            ),
            child: child,
          ),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {this.icon, super.key});
  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, color: AuraColors.red, size: 18),
          const SizedBox(width: 8),
        ],
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    letterSpacing: -0.2))),
      ]);
}

class RedGradientHeader extends StatelessWidget {
  const RedGradientHeader({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
              colors: <Color>[Color(0xFFE11D2E), Color(0xFF74121C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          border: Border.all(color: const Color(0x30FFFFFF)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
                color: Color(0x24E11D2E),
                blurRadius: 30,
                offset: Offset(0, 12)),
          ],
        ),
        child: child,
      );
}

class AuraSwitch extends StatelessWidget {
  const AuraSwitch({
    required this.value,
    required this.onChanged,
    this.width = 50.0,
    this.height = 28.0,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final thumbSize = height - 6.0;
    final enabled = onChanged != null;

    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: enabled ? () => onChanged!(!value) : null,
        behavior: HitTestBehavior.opaque,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: enabled ? 1.0 : 0.45,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeInOutCubic,
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height / 2),
              gradient: value
                  ? const LinearGradient(
                      colors: [
                        Color(0xFFFF3B47),
                        Color(0xFFE11D2E),
                        Color(0xFFB31220),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : const LinearGradient(
                      colors: [
                        Color(0xFF1E1E24),
                        Color(0xFF121216),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              border: Border.all(
                color: value
                    ? const Color(0xFFFF5E69)
                    : const Color(0x38FFFFFF),
                width: 1.2,
              ),
              boxShadow: value
                  ? const [
                      BoxShadow(
                        color: Color(0x66E11D2E),
                        blurRadius: 10,
                        spreadRadius: 1,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: Color(0x88000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeInOutCubic,
                  alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3.0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeInOutCubic,
                      width: thumbSize,
                      height: thumbSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: value ? Colors.white : const Color(0xFFC7C7CF),
                        boxShadow: [
                          BoxShadow(
                            color: value
                                ? const Color(0x55E11D2E)
                                : const Color(0x88000000),
                            blurRadius: value ? 8 : 4,
                            spreadRadius: value ? 1 : 0,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          width: value ? 6.0 : 4.0,
                          height: value ? 6.0 : 4.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: value ? AuraColors.red : const Color(0xFF55555F),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

