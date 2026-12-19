import 'package:flutter/material.dart';
import 'package:itinera/core/app_colors.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFDCEFF7), Color(0xFFF4FAFD)],
            ),
          ),
        ),
        Positioned(
          top: -60,
          right: -40,
          child: _Blob(color: AppColors.primary, size: 240),
        ),
        const Positioned(
          top: 320,
          left: -90,
          child: _Blob(color: Color(0xFF5CC6D0), size: 260),
        ),
        const Positioned(
          bottom: 100,
          right: -70,
          child: _Blob(color: Color(0xFF7FB7E6), size: 240),
        ),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.35),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}