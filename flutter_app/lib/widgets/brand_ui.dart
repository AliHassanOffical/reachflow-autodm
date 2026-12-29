import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Custom vector brand icons matching the exact SVG icons from ReachFlow HTML
class PlatformBrandIcon extends StatelessWidget {
  final String platform;
  final double size;

  const PlatformBrandIcon({
    super.key,
    required this.platform,
    this.size = 14,
  });

  @override
  Widget build(BuildContext context) {
    final key = platform.toLowerCase();
    if (key.contains('instagram')) {
      return CustomPaint(
        size: Size(size, size),
        painter: _InstagramIconPainter(),
      );
    } else if (key.contains('facebook')) {
      return CustomPaint(
        size: Size(size, size),
        painter: _FacebookIconPainter(),
      );
    } else if (key.contains('linkedin')) {
      return CustomPaint(
        size: Size(size, size),
        painter: _LinkedInIconPainter(),
      );
    } else if (key.contains('telegram')) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Color(0xFF26A5E4),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.send_rounded, size: size * 0.58, color: Colors.white),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.alternate_email_rounded,
          size: size * 0.62, color: Colors.white),
    );
  }
}

class _InstagramIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final stroke = Paint()
      ..color = const Color(0xFFE1306C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * s;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2.5 * s, 2.5 * s, 19 * s, 19 * s),
        Radius.circular(5.5 * s),
      ),
      stroke,
    );
    canvas.drawCircle(Offset(12 * s, 12 * s), 4.2 * s, stroke);
    canvas.drawCircle(
      Offset(17.5 * s, 6.5 * s),
      1.3 * s,
      Paint()..color = const Color(0xFFE1306C),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FacebookIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.drawCircle(
      Offset(12 * s, 12 * s),
      10 * s,
      Paint()..color = const Color(0xFF1877F2),
    );
    final path = Path()
      ..moveTo(15.1 * s, 12.7 * s)
      ..lineTo(15.6 * s, 9.8 * s)
      ..lineTo(12.8 * s, 9.8 * s)
      ..lineTo(12.8 * s, 7.9 * s)
      ..cubicTo(12.8 * s, 7.1 * s, 13.2 * s, 6.3 * s, 14.5 * s, 6.3 * s)
      ..lineTo(15.8 * s, 6.3 * s)
      ..lineTo(15.8 * s, 3.8 * s)
      ..cubicTo(15.8 * s, 3.8 * s, 14.6 * s, 3.6 * s, 13.5 * s, 3.6 * s)
      ..cubicTo(11.2 * s, 3.6 * s, 9.7 * s, 5.0 * s, 9.7 * s, 7.5 * s)
      ..lineTo(9.7 * s, 9.8 * s)
      ..lineTo(7.1 * s, 9.8 * s)
      ..lineTo(7.1 * s, 12.7 * s)
      ..lineTo(9.7 * s, 12.7 * s)
      ..lineTo(9.7 * s, 19.9 * s)
      ..cubicTo(10.2 * s, 20.0 * s, 10.7 * s, 20.0 * s, 11.3 * s, 20.0 * s)
      ..cubicTo(11.8 * s, 20.0 * s, 12.3 * s, 20.0 * s, 12.8 * s, 19.9 * s)
      ..lineTo(12.8 * s, 12.7 * s)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LinkedInIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2 * s, 2 * s, 20 * s, 20 * s),
        Radius.circular(4 * s),
      ),
      Paint()..color = const Color(0xFF0A66C2),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: 'in',
        style: TextStyle(
          color: Colors.white,
          fontSize: 13 * s,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2 - 0.5 * s),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NavItemSpec {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const NavItemSpec({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

/// Exact curved-notch floating bottom navigation bar matching ReachFlow HTML SVG
class NotchedFloatingNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final List<NavItemSpec> items;
  final Color surfaceColor;
  final Color borderColor;
  final Color primaryColor;
  final Color activeTextColor;
  final Color inactiveColor;

  const NotchedFloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.items,
    required this.surfaceColor,
    required this.borderColor,
    required this.primaryColor,
    required this.activeTextColor,
    required this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final barHeight = 64.0;
          final slotWidth = width / items.length;
          final targetCx = slotWidth * (selectedIndex + 0.5);

          return TweenAnimationBuilder<double>(
            tween: Tween<double>(end: targetCx),
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            builder: (context, animatedCx, _) {
              return SizedBox(
                height: barHeight + 22,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    // Curved notch background painter with soft upward shadow
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: barHeight,
                      child: CustomPaint(
                        painter: _CurvedNotchBarPainter(
                          notchCenterX: animatedCx,
                          fillColor: surfaceColor,
                          borderColor: borderColor,
                        ),
                      ),
                    ),

                    // Interactive nav items grid
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: barHeight + 22,
                      child: Row(
                        children: List.generate(items.length, (i) {
                          final item = items[i];
                          final isActive = i == selectedIndex;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onTap(i),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    width: isActive ? 48 : 30,
                                    height: isActive ? 48 : 30,
                                    transform: Matrix4.translationValues(
                                      0,
                                      isActive ? -10 : 0,
                                      0,
                                    ),
                                    decoration: isActive
                                        ? BoxDecoration(
                                            color: surfaceColor,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: borderColor,
                                              width: 1,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF191C1C)
                                                    .withOpacity(0.10),
                                                blurRadius: 10,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          )
                                        : null,
                                    child: Icon(
                                      isActive ? item.activeIcon : item.icon,
                                      size: isActive ? 24 : 22,
                                      color: isActive
                                          ? primaryColor
                                          : inactiveColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                      color: isActive
                                          ? activeTextColor
                                          : inactiveColor,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CurvedNotchBarPainter extends CustomPainter {
  final double notchCenterX;
  final Color fillColor;
  final Color borderColor;

  _CurvedNotchBarPainter({
    required this.notchCenterX,
    required this.fillColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = notchCenterX.clamp(38.0, w - 38.0);

    // Proportional curved notch matching the HTML SVG (works at any screen width)
    final notchHalf = 34.0;
    final notchDepth = 29.0;
    final left = (cx - notchHalf).clamp(0.0, w);
    final right = (cx + notchHalf).clamp(0.0, w);
    final c1 = left + 11.0;
    final c2 = cx - 21.0;
    final c3 = cx + 21.0;
    final c4 = right - 11.0;

    final path = Path();
    if (cx < 58) {
      path.moveTo(8, 0);
    } else {
      path.moveTo(20, 0);
      path.lineTo(left, 0);
    }

    path.cubicTo(c1, 0, c2, notchDepth, cx, notchDepth);
    path.cubicTo(c3, notchDepth, c4, 0, right, 0);

    if (cx > w - 58) {
      path.quadraticBezierTo(w, 0, w, 10);
    } else {
      path.lineTo(w - 20, 0);
      path.arcToPoint(Offset(w, 20), radius: const Radius.circular(20));
    }

    path.lineTo(w, h - 20);
    path.arcToPoint(Offset(w - 20, h), radius: const Radius.circular(20));
    path.lineTo(20, h);
    path.arcToPoint(Offset(0, h - 20), radius: const Radius.circular(20));

    if (cx < 58) {
      path.lineTo(0, 10);
      path.arcToPoint(const Offset(8, 0), radius: const Radius.circular(9));
    } else {
      path.lineTo(0, 20);
      path.arcToPoint(const Offset(20, 0), radius: const Radius.circular(20));
    }
    path.close();

    // Upward soft ambient shadow
    canvas.drawShadow(path, const Color(0xFF191C1C).withOpacity(0.10), 10, true);
    canvas.drawPath(path, Paint()..color = fillColor);

    // Subtle crisp edge border
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor.withOpacity(0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant _CurvedNotchBarPainter oldDelegate) {
    return oldDelegate.notchCenterX != notchCenterX ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
  }
}

/// Platform chip pill ("Instagram", "Facebook", "LinkedIn", "Telegram")
class PlatformPill extends StatelessWidget {
  final String name;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;

  const PlatformPill({
    super.key,
    required this.name,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PlatformBrandIcon(platform: name, size: 14),
          const SizedBox(width: 5),
          Text(
            name,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

/// Safe thumbnail image with asset loading & tasteful gradient placeholder
class ReelThumbnail extends StatelessWidget {
  final String? assetPath;
  final double width;
  final double height;
  final double borderRadius;
  final Color fallbackColor;
  final IconData fallbackIcon;

  const ReelThumbnail({
    super.key,
    this.assetPath,
    this.width = 80,
    this.height = 96,
    this.borderRadius = 16,
    this.fallbackColor = const Color(0xFFECEEFF),
    this.fallbackIcon = Icons.movie_creation_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: assetPath != null
            ? Image.asset(
                assetPath!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [fallbackColor, fallbackColor.withOpacity(0.65)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        fallbackIcon,
        color: const Color(0xFF281A8A).withOpacity(0.65),
        size: 30,
      ),
    );
  }
}
