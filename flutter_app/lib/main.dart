import 'features/demo/demo_player_state.dart';
import 'features/ui/rive_home_hero.dart';
import 'features/ui/mafia_section_screen.dart';
import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await rive.RiveNative.init();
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
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B0812),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF151020),
          indicatorColor: purple.withValues(alpha: .22),
          labelTextStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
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

  void _showUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('این بخش تا آماده‌شدن سرور در این نسخه غیرفعال است.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF9B5CFF);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0812),
        titleSpacing: 16,
        title: AnimatedBuilder(
          animation: DemoPlayerState.instance,
          builder: (context, _) {
            final player = DemoPlayerState.instance;
            return Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: player.selectedFrame == 'قاب طلایی'
                          ? const Color(0xFFFFD166)
                          : player.selectedFrame == 'قاب سلطنتی'
                              ? const Color(0xFF9B5CFF)
                              : Colors.white54,
                      width: 2,
                    ),
                  ),
                  child: const CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(0xFF382451),
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(player.displayName,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(player.selectedBadge,
                        style: const TextStyle(fontSize: 10, color: Color(0xFFFFD166))),
                  ],
                ),
              ],
            );
          },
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
                child: AnimatedBuilder(
                  animation: DemoPlayerState.instance,
                  builder: (context, _) => Row(
                    children: [
                      const Icon(Icons.monetization_on, color: Color(0xFFFFD166), size: 17),
                      const SizedBox(width: 5),
                      Text('${DemoPlayerState.instance.coins}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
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
            const RiveHomeHero(),
            const SizedBox(height: 20),
            const Text('شروع بازی',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.meeting_room_rounded,
              title: 'ورود به اتاق',
              subtitle: 'پیوستن به یک بازی آنلاین',
              onTap: _showUnavailable,
            ),
            const SizedBox(height: 10),
            _ActionCard(
              icon: Icons.add_circle_outline_rounded,
              title: 'ساخت اتاق خصوصی',
              subtitle: 'ساخت اتاق و دعوت از دوستان',
              onTap: _showUnavailable,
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
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MafiaSectionScreen(section: MafiaSection.friends))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickTile(
                    icon: Icons.storefront_rounded,
                    label: 'فروشگاه',
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MafiaSectionScreen(section: MafiaSection.store))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickTile(
                    icon: Icons.emoji_events_rounded,
                    label: 'رتبه‌بندی',
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MafiaSectionScreen(section: MafiaSection.rankings))),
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
          if (index == 0) {
            setState(() => _selectedTab = 0);
          } else if (index == 1) {
            _showUnavailable();
          } else if (index == 2) {
            Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const MafiaSectionScreen(section: MafiaSection.rankings),
            ));
          } else if (index == 3) {
            Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const MafiaSectionScreen(section: MafiaSection.profile),
            ));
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
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF251832), Color(0xFF15101D)],
            ),
            border: Border.all(color: const Color(0xFF51376A)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF9B5CFF).withValues(alpha: .07),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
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
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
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
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF251832), Color(0xFF15101D)],
            ),
            border: Border.all(color: const Color(0xFF49345C)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 5),
            child: Column(
              children: [
                Icon(icon, color: const Color(0xFFC9A4FF), size: 25),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
