import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class MafiaSceneBanner extends StatelessWidget {
  const MafiaSceneBanner({
    super.key,
    required this.isNight,
    required this.title,
    required this.subtitle,
    this.height = 190,
  });

  final bool isNight;
  final String title;
  final String subtitle;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _CityPainter(isNight: isNight)),
            Positioned(
              top: 16,
              right: 18,
              child: Icon(
                isNight ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                color: isNight ? const Color(0xFFE5D9B5) : const Color(0xFFFFD27A),
                size: 31,
              ),
            ),
            Positioned(
              right: 18,
              left: 18,
              bottom: 17,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(
                    color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                  )),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(
                    color: Color(0xFFE5DED2), fontSize: 11,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 5)],
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityPainter extends CustomPainter {
  const _CityPainter({required this.isNight});
  final bool isNight;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final sky = Paint()..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isNight
          ? const [Color(0xFF101A32), Color(0xFF303044), Color(0xFF684A3A)]
          : const [Color(0xFF477A9B), Color(0xFFB7A27B), Color(0xFF51483D)],
    ).createShader(rect);
    canvas.drawRect(rect, sky);

    final celestial = Paint()..color = isNight
        ? const Color(0xFFE9E2C8).withValues(alpha: .88)
        : const Color(0xFFFFD27A);
    canvas.drawCircle(Offset(size.width * .78, size.height * .25), 21, celestial);

    if (isNight) {
      final star = Paint()..color = Colors.white.withValues(alpha: .75);
      for (var i = 0; i < 22; i++) {
        final x = (i * 47.0 + 19) % size.width;
        final y = (i * 23.0 + 13) % (size.height * .48);
        canvas.drawCircle(Offset(x, y), i.isEven ? 1.5 : 1, star);
      }
    }

    final ground = Paint()..color = isNight
        ? const Color(0xFF111722)
        : const Color(0xFF293C36);
    canvas.drawRect(Rect.fromLTWH(0, size.height * .79, size.width, size.height * .21), ground);

    final buildingColors = isNight
        ? const [Color(0xFF1A2130), Color(0xFF242738), Color(0xFF171E2A)]
        : const [Color(0xFF51483F), Color(0xFF685A49), Color(0xFF3E4944)];
    for (var i = 0; i < 8; i++) {
      final w = size.width / 9;
      final h = size.height * (.25 + ((i * 13) % 4) * .075);
      final x = i * w + (i.isOdd ? 2 : 0);
      final y = size.height * .8 - h;
      final paint = Paint()..color = buildingColors[i % buildingColors.length];
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w + 3, h), const Radius.circular(3)),
        paint,
      );
      final window = Paint()..color = (isNight ? const Color(0xFFD9B77B) : const Color(0xFFD7C9A6))
          .withValues(alpha: isNight ? .65 : .28);
      for (var row = 0; row < 3; row++) {
        for (var col = 0; col < 2; col++) {
          canvas.drawRect(Rect.fromLTWH(x + 5 + col * 9, y + 9 + row * 13, 4, 6), window);
        }
      }
    }
    final vignette = Paint()
      ..shader = RadialGradient(
        colors: [Colors.transparent, Colors.black.withValues(alpha: .45)],
        stops: const [.35, 1],
      ).createShader(rect);
    canvas.drawRect(rect, vignette);
  }

  @override
  bool shouldRepaint(covariant _CityPainter oldDelegate) => oldDelegate.isNight != isNight;
}

class MafiaAvatar extends StatelessWidget {
  const MafiaAvatar({
    super.key,
    required this.name,
    this.size = 58,
    this.isHost = false,
    this.isAlive = true,
    this.isSelected = false,
    this.index = 0,
  });

  final String name;
  final double size;
  final bool isHost;
  final bool isAlive;
  final bool isSelected;
  final int index;

  static const _colors = [
    Color(0xFF78604B), Color(0xFF4F7180), Color(0xFF72566E),
    Color(0xFF65764F), Color(0xFF826A45), Color(0xFF4F637D),
  ];

  @override
  Widget build(BuildContext context) {
    final first = name.trim().isEmpty ? '؟' : name.trim().characters.first;
    final color = _colors[index.abs() % _colors.length];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withValues(alpha: .95), AppTheme.surfaceAlt],
            ),
            border: Border.all(
              color: isSelected ? AppTheme.accent : isHost ? AppTheme.accent.withValues(alpha: .75) : Colors.white24,
              width: isSelected ? 3 : 2,
            ),
            boxShadow: [BoxShadow(color: color.withValues(alpha: .25), blurRadius: 13)],
          ),
          child: Text(first, style: TextStyle(
            color: Colors.white, fontSize: size * .42, fontWeight: FontWeight.w900,
          )),
        ),
        if (isHost)
          Positioned(
            top: -3, right: -3,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: AppTheme.accent, shape: BoxShape.circle),
              child: const Icon(Icons.workspace_premium_rounded, size: 11, color: Color(0xFF211A12)),
            ),
          ),
        Positioned(
          bottom: 0, left: 0,
          child: Container(
            width: 13, height: 13,
            decoration: BoxDecoration(
              color: isAlive ? const Color(0xFF62C68A) : const Color(0xFF85858A),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.surface, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class MafiaRoleCard extends StatelessWidget {
  const MafiaRoleCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? color : const Color(0xFF343744), width: isSelected ? 2 : 1),
            gradient: LinearGradient(
              begin: Alignment.topRight, end: Alignment.bottomLeft,
              colors: [color.withValues(alpha: isSelected ? .2 : .09), AppTheme.surface],
            ),
          ),
          child: Row(children: [
            Container(
              width: 52, height: 62,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: color.withValues(alpha: .55)),
              ),
              child: Icon(icon, color: color, size: 29),
            ),
            const SizedBox(width: 13),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                const SizedBox(height: 5),
                Text(description, style: const TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.6)),
              ],
            )),
            Icon(isSelected ? Icons.check_circle : Icons.circle_outlined, color: isSelected ? color : AppTheme.muted),
          ]),
        ),
      ),
    );
  }
}
