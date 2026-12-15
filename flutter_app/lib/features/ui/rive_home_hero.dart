import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart' as animated;

/// Rive-powered home hero. Until the .riv design is exported from the Rive
/// editor and added to assets/rive, a matching Flutter fallback is displayed.
class RiveHomeHero extends StatefulWidget {
  const RiveHomeHero({super.key});

  static const assetPath = 'assets/rive/mafia_home_hero.riv';

  @override
  State<RiveHomeHero> createState() => _RiveHomeHeroState();
}



class _FallbackHomeHero extends StatelessWidget {
  const _FallbackHomeHero();

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF9B5CFF);
    return Container(
      height: 190,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF51258A),
            Color(0xFF211333),
            Color(0xFF171020),
          ],
        ),
        border: Border.all(color: purple.withValues(alpha: .4)),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: .12),
            blurRadius: 28,
            spreadRadius: 1,
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              animated.RiveAnimatedIcon(
                riveIcon: animated.RiveIcon.home,
                width: 28,
                height: 28,
                color: Color(0xFFFFD166),
                strokeWidth: 2.5,
                loopAnimation: true,
                semanticLabel: 'خانه',
              ),
              SizedBox(width: 8),
              Text(
                'MAFIA ONLINE',
                style: TextStyle(
                  color: Color(0xFFE9D9FF),
                  fontSize: 11,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'شب بازی، روزِ تصمیم',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 7),
          Text(
            'دوستانت را جمع کن و وارد بازی شو',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          Spacer(),
          Row(
            children: [
              Icon(Icons.groups_rounded, color: Color(0xFFD8B8FF), size: 18),
              SizedBox(width: 7),
              Text(
                'اتاق‌های چندنفره تا ۲۰ بازیکن',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFE9D9FF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
