import 'dart:ui';

import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

class AppGlassBottomNavItem {
  const AppGlassBottomNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class AppGlassBottomNav extends StatelessWidget {
  const AppGlassBottomNav({
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
    this.onCenterPressed,
    super.key,
  }) : assert(items.length == 4, 'AppGlassBottomNav expects four items.');

  final List<AppGlassBottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback? onCenterPressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 370;
        final centerGap = compact ? 74.0 : 88.0;

        return SizedBox(
          height: 118,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              const Positioned(top: 0, child: _VoiceCradle()),
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: _DockMaterial(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
                    child: Row(
                      children: [
                        _NavItemButton(
                          item: items[0],
                          selected: selectedIndex == 0,
                          compact: compact,
                          onTap: () => onItemSelected(0),
                        ),
                        _NavItemButton(
                          item: items[1],
                          selected: selectedIndex == 1,
                          compact: compact,
                          onTap: () => onItemSelected(1),
                        ),
                        SizedBox(width: centerGap),
                        _NavItemButton(
                          item: items[2],
                          selected: selectedIndex == 2,
                          compact: compact,
                          onTap: () => onItemSelected(2),
                        ),
                        _NavItemButton(
                          item: items[3],
                          selected: selectedIndex == 3,
                          compact: compact,
                          onTap: () => onItemSelected(3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                child: _CenterVoiceButton(onPressed: onCenterPressed),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DockMaterial extends StatelessWidget {
  const _DockMaterial({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.36),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 28,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF22354E).withValues(alpha: 0.82),
                  const Color(0xFF0A1525).withValues(alpha: 0.90),
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 18,
                  right: 18,
                  top: 0,
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: 0.22),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VoiceCradle extends StatelessWidget {
  const _VoiceCradle();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 126,
      height: 92,
      child: CustomPaint(painter: const _VoiceCradlePainter()),
    );
  }
}

class _VoiceCradlePainter extends CustomPainter {
  const _VoiceCradlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, 44);

    final glowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(center, 41, glowPaint);

    final baseRect = Rect.fromLTWH(8, 24, size.width - 16, 60);
    final cradlePath = Path()
      ..moveTo(11, 84)
      ..cubicTo(18, 58, 27, 45, 41, 40)
      ..cubicTo(48, 37, 47, 26, 53, 20)
      ..cubicTo(58, 15, 68, 15, 73, 20)
      ..cubicTo(79, 26, 78, 37, 85, 40)
      ..cubicTo(99, 45, 108, 58, 115, 84)
      ..quadraticBezierTo(size.width / 2, 91, 11, 84)
      ..close();
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF223A55), Color(0xFF0A1525)],
      ).createShader(baseRect);
    canvas.drawPath(cradlePath, basePaint);

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.12);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 43),
      0.72,
      1.70,
      false,
      rimPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 43),
      3.86,
      1.70,
      false,
      rimPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _VoiceCradlePainter oldDelegate) => false;
}

class _CenterVoiceButton extends StatelessWidget {
  const _CenterVoiceButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'إدخال صوتي',
      child: Semantics(
        button: true,
        label: 'تسجيل مصروف بالصوت',
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkResponse(
            onTap: onPressed,
            radius: 38,
            customBorder: const CircleBorder(),
            child: Ink(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                  width: 1.2,
                ),
                gradient: const RadialGradient(
                  center: Alignment(0, -0.42),
                  radius: 0.96,
                  colors: [
                    Color(0xFF70F0D0),
                    Color(0xFF20B999),
                    Color(0xFF0E2435),
                  ],
                  stops: [0.0, 0.42, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.30),
                    blurRadius: 22,
                    spreadRadius: 1,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.38),
                    blurRadius: 20,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.mic_rounded,
                color: Color(0xFF06231D),
                size: 31,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemButton extends StatelessWidget {
  const _NavItemButton({
    required this.item,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final AppGlassBottomNavItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;

    return Expanded(
      child: Tooltip(
        message: item.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: Curves.easeOutCubic,
              height: 62,
              padding: EdgeInsets.symmetric(horizontal: compact ? 2 : 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: selected
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : Colors.transparent,
                border: Border.all(
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.18)
                      : Colors.transparent,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, color: color, size: selected ? 23 : 21),
                  const SizedBox(height: 5),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: color,
                      fontSize: compact ? 10.2 : 11.2,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
