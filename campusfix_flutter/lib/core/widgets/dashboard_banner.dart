// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import 'motion_widgets.dart';

/// A responsive workspace introduction with an original campus illustration.
class DashboardBanner extends StatelessWidget {
  const DashboardBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
  });

  final String eyebrow;
  final String title;
  final String description;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedEntrance(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showArt = constraints.maxWidth >= 760;
          return Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              gradient: const LinearGradient(
                colors: [
                  AppPalette.deepIndigo,
                  AppPalette.midIndigo,
                  AppPalette.deepCyan,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(constraints.maxWidth < 500 ? 20 : 28),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF67E8F9),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                eyebrow.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppPalette.paleCyan,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          title,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFFE0E7FF),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF29245F),
                          ),
                          onPressed: onAction,
                          icon: Icon(actionIcon, size: 18),
                          label: Text(actionLabel),
                        ),
                      ],
                    ),
                  ),
                  if (showArt) ...[
                    const SizedBox(width: 18),
                    const SizedBox(
                      width: 270,
                      height: 156,
                      child: ExcludeSemantics(
                        child: CustomPaint(painter: _CampusIllustration()),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CampusIllustration extends CustomPainter {
  const _CampusIllustration();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 174);
    final grid = Paint()
      ..color = const Color(0x2467E8F9)
      ..strokeWidth = 1;
    for (var i = -6; i <= 12; i++) {
      final x = i * 27.0;
      canvas.drawLine(Offset(x, 174), Offset(x + 174, 0), grid);
      canvas.drawLine(Offset(x, 0), Offset(x + 174, 174), grid);
    }
    void face(List<Offset> points, Color fill) {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xAA8EE9F5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    void building(double x, double y, double w, double h) {
      final front = Offset(x, y);
      final right = Offset(x + w, y - w * .36);
      final depth = Offset(17, 9);
      final down = Offset(0, h);
      face([
        front,
        right,
        right + depth,
        front + depth,
      ], const Color(0xFF48ABC4));
      face([
        front,
        front + depth,
        front + depth + down,
        front + down,
      ], const Color(0xFF315B92));
      face([
        front + depth,
        right + depth,
        right + depth + down,
        front + depth + down,
      ], const Color(0xFF397CA7));
      final window = Paint()
        ..color = const Color(0xFF9CECF3)
        ..strokeWidth = 2;
      for (var col = 1; col <= 3; col++) {
        for (var row = 1; row <= 3; row++) {
          final start = Offset(
            x + 17 + w * col / 4,
            y + 9 - w * .36 * col / 4 + h * row / 4,
          );
          canvas.drawLine(start, start + Offset(w / 9, -w * .04), window);
        }
      }
    }

    building(37, 96, 50, 47);
    building(103, 51, 64, 91);
    building(194, 88, 53, 54);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CampusIllustration oldDelegate) => false;
}
