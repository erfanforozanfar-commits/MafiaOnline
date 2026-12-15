import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 23,
                        backgroundColor: AppTheme.surfaceAlt,
                        child: Icon(Icons.person_outline, color: AppTheme.accent),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('خوش آمدی', style: TextStyle(color: AppTheme.muted)),
                            SizedBox(height: 3),
                            Text('بازیکن مافیا', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [Color(0xFF383044), Color(0xFF1D202B), Color(0xFF171920)],
                      ),
                      border: Border.all(color: const Color(0xFF5A4A39)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('شب، شهر را فرا گرفته...', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        const Text('وقتشه نقش خودت رو پیدا کنی', style: TextStyle(fontSize: 22, height: 1.5, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => context.go('/rooms'),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 13),
                              child: Text('شروع بازی'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text('دسترسی سریع', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _QuickAction(icon: Icons.meeting_room_outlined, title: 'اتاق‌ها', onTap: () => context.go('/rooms')),
                      const SizedBox(width: 10),
                      _QuickAction(icon: Icons.people_outline, title: 'دوستان', onTap: () => context.go('/social')),
                      const SizedBox(width: 10),
                      _QuickAction(icon: Icons.person_outline, title: 'پروفایل', onTap: () => context.go('/profile')),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text('اطلاعیه‌ها', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.campaign_outlined, color: AppTheme.accent, size: 28),
                        SizedBox(width: 12),
                        Expanded(child: Text('به‌زودی رویدادها و خبرهای بازی در این قسمت نمایش داده می‌شوند.', style: TextStyle(color: AppTheme.muted, height: 1.6))),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          const paths = ['/', '/rooms', '/social', '/profile'];
          context.go(paths[index]);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'خانه'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'بازی'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'اجتماعی'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'من'),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF30333E)),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.accent, size: 25),
              const SizedBox(height: 9),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
