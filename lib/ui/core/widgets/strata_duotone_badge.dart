import 'package:material_ui/material_ui.dart';

class StrataDuotoneBadge extends StatelessWidget {
  const StrataDuotoneBadge({
    super.key,
    required this.icon,
    required this.color,
    required this.backgroundColor,
    this.size = 34,
    this.iconSize = 18,
  });

  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}
