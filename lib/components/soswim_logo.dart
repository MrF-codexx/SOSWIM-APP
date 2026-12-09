import 'package:material_ui/material_ui.dart';

class SoswimBadge extends StatelessWidget {
  final double size;

  const SoswimBadge({super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00B4D8).withValues(alpha: 0.35),
            blurRadius: size * 0.22,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'Pics/Logo.png',
          fit: BoxFit.fill,
        ),
      ),
    );
  }
}


