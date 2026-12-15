import 'features/rooms/mafia_room_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MafiaOnlineApp());
}

class MafiaOnlineApp extends StatelessWidget {
  const MafiaOnlineApp({super.key});

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF9B5CFF);
    return MaterialApp(
      title: 'مافیا آنلاین',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0812),
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
          surface: const Color(0xFF151020),
        ),
        fontFamily: 'Roboto',
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF34204F),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF9B5CFF);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0812),
        titleSpacing: 16,
        title: const Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: Color(0xFF382451),
              child: Icon(Icons.person, color: Colors.white),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('بازیکن مهمان',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text('خوش آمدی به مافیا آنلاین',
                    style: TextStyle(fontSize: 10, color: Colors.white60)),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF211632),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: purple.withValues(alpha: .45)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.monetization_on, color: Color(0xFFFFD166), size: 17),
                    SizedBox(width: 5),
                    Text('۵۰۰', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 22),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF51258A), Color(0xFF211333), Color(0xFF171020)],
                ),
                border: Border.all(color: purple.withValues(alpha: .35)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مافیا آنلاین',
                      style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                  SizedBox(height: 7),
                  Text('دوستانت را جمع کن و وارد بازی شو',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  SizedBox(height: 18),
                  Row(
                    children: [
                      Icon(Icons.groups_rounded, color: Color(0xFFD8B8FF)),
                      SizedBox(width: 7),
                      Text('اتاق‌های چندنفره تا ۲۰ بازیکن',
                          style: TextStyle(fontSize: 12, color: Color(0xFFE9D9FF))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('شروع بازی',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.meeting_room_rounded,
              title: 'ورود به اتاق',
              subtitle: 'پیوستن به یک بازی آنلاین',
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MafiaRoomScreen())),
            ),
            const SizedBox(height: 10),
            _ActionCard(
              icon: Icons.add_circle_outline_rounded,
              title: 'ساخت اتاق خصوصی',
              subtitle: 'ساخت اتاق و دعوت از دوستان',
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MafiaRoomScreen())),
            ),
            const SizedBox(height: 20),
            const Text('دسترسی سریع',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickTile(
                    icon: Icons.people_alt_rounded,
                    label: 'دوستان',
                    onTap: () => _showMessage('بخش دوستان در حال توسعه است.'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickTile(
                    icon: Icons.storefront_rounded,
                    label: 'فروشگاه',
                    onTap: () => _showMessage('فروشگاه در حال توسعه است.'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickTile(
                    icon: Icons.emoji_events_rounded,
                    label: 'رتبه‌بندی',
                    onTap: () => _showMessage('رتبه‌بندی در حال توسعه است.'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF151020),
        indicatorColor: purple.withValues(alpha: .22),
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() => _selectedTab = index);
          if (index != 0) {
            _showMessage(const [
              'خانه',
              'بازی‌ها در حال توسعه است.',
              'رتبه‌بندی در حال توسعه است.',
              'پروفایل در حال توسعه است.',
            ][index]);
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'خانه'),
          NavigationDestination(icon: Icon(Icons.sports_esports_rounded), label: 'بازی‌ها'),
          NavigationDestination(icon: Icon(Icons.leaderboard_rounded), label: 'رتبه‌بندی'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'پروفایل'),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF171220),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF38264F)),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF35204D),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: const Color(0xFFC9A4FF)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: const TextStyle(color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: Colors.white54),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF171220),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 5),
          child: Column(
            children: [
              Icon(icon, color: const Color(0xFFC9A4FF), size: 25),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
