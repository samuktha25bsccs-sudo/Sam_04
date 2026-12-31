import 'package:material_ui/material_ui.dart';

class RoutineIllustration extends StatelessWidget {
  const RoutineIllustration({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final width = compact ? 164.0 : 232.0;
    final height = compact ? 124.0 : 174.0;
    final cardWidth = compact ? 132.0 : 182.0;
    final cardHeight = compact ? 100.0 : 140.0;

    return ExcludeSemantics(
      child: SizedBox(
        key: const ValueKey('routine-illustration'),
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              right: 3,
              child: Container(
                width: cardWidth,
                height: cardHeight,
                padding: EdgeInsets.all(compact ? 10 : 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE7EAE5)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14283B35),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.wb_sunny_rounded,
                          size: 18,
                          color: Color(0xFFCE9855),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'My day',
                          style: TextStyle(
                            fontSize: compact ? 12 : 14,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF34433D),
                          ),
                        ),
                      ],
                    ),
                    _IllustratedStep(
                      icon: Icons.check_circle_rounded,
                      label: 'Get ready',
                      color: const Color(0xFF5C9B82),
                      compact: compact,
                    ),
                    _IllustratedStep(
                      icon: Icons.circle_outlined,
                      label: 'Breakfast',
                      color: const Color(0xFF9A8AC8),
                      compact: compact,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              bottom: compact ? 1 : 7,
              child: Container(
                width: compact ? 38 : 48,
                height: compact ? 38 : 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAE5F5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite_rounded,
                  size: compact ? 20 : 24,
                  color: const Color(0xFF8A78B7),
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: compact ? 0 : 2,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 10,
                  vertical: compact ? 5 : 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBCF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: compact ? 14 : 16,
                      color: const Color(0xFFCC8A22),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Well done',
                      style: TextStyle(
                        fontSize: compact ? 9 : 10,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF765322),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IllustratedStep extends StatelessWidget {
  const _IllustratedStep({
    required this.icon,
    required this.label,
    required this.color,
    required this.compact,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: compact ? 13 : 16, color: color),
      SizedBox(width: compact ? 4 : 5),
      Text(
        label,
        style: TextStyle(
          fontSize: compact ? 9 : 11,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF58635D),
        ),
      ),
    ],
  );
}
