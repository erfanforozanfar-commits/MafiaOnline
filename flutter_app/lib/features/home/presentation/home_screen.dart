import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/mafia_bottom_navigation.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const _HomeHeader(),
                  const SizedBox(height: 22),
                  const _WalletStrip(),
                  const SizedBox(height: 22),
                  _MainGameBanner(onTap: () => context.go('/rooms')),
                  const SizedBox(height: 28),
                  const _SectionHeading(title: 'ورود به دنیای بازی', subtitle: 'مسیر موردنظرت را انتخاب کن'),
                  const SizedBox(height: 14),
                  _GameModeTile(
                    icon: Icons.meeting_room_rounded,
                    title: 'اتاق‌های بازی',
                    subtitle: 'ساخت اتاق یا ورود به لابی',
                    accent: AppTheme.accent,
                    onTap: () => context.go('/rooms'),
                  ),
                  const SizedBox(height: 10),
                  _GameModeTile(
                    icon: Icons.people_alt_rounded,
                    title: 'دوستان و گروه‌ها',
                    subtitle: 'مدیریت ارتباطات بازیکنان',
                    accent: const Color(0xFF78A9C8),
                    onTap: () => context.go('/social'),
                  ),
                  const SizedBox(height: 10),
                  _GameModeTile(
                    icon: Icons.shuffle_rounded,
                    title: 'بازی تصادفی',
                    subtitle: 'پیداکردن مسابقه و جعبه‌های جایزه روزانه',
                    accent: AppTheme.accent,
                    onTap: () => context.go('/random-game'),
                  ),
                  const SizedBox(height: 10),
                  _GameModeTile(
                    icon: Icons.groups_rounded,
                    title: 'گروه‌ها',
                    subtitle: 'درخواست ساخت و قوانین مدیریت گروه',
                    accent: const Color(0xFF78A9C8),
                    onTap: () => context.go('/groups'),
                  ),
                  const SizedBox(height: 10),
                  _GameModeTile(
                    icon: Icons.tune_rounded,
                    title: 'تنظیمات بازی و گردانندگی',
                    subtitle: 'سناریوی جوکر و اختیارات گرداننده‌ها',
                    accent: const Color(0xFFB88C72),
                    onTap: () => context.go('/game-settings'),
                  ),
                  const SizedBox(height: 10),
                  _GameModeTile(
                    icon: Icons.confirmation_number_outlined,
                    title: 'کدهای رفرال',
                    subtitle: 'کد دائمی بازیکن و کد شناسایی گروه',
                    accent: AppTheme.accent,
                    onTap: () => context.go('/referrals'),
                  ),
                  const SizedBox(height: 10),
                  _GameModeTile(icon: Icons.storefront_rounded, title: 'فروشگاه و کیف پول', subtitle: 'آیتم‌ها و موجودی نمایشی', accent: AppTheme.accent, onTap: () => context.go('/store')),
                  const SizedBox(height: 10),
                  _GameModeTile(icon: Icons.chat_bubble_outline_rounded, title: 'پیام‌ها', subtitle: 'گفت‌وگوی آزمایشی', accent: const Color(0xFF78A9C8), onTap: () => context.go('/messages')),
                  const SizedBox(height: 10),
                  _GameModeTile(icon: Icons.style_rounded, title: 'انتخاب نقش و مسابقه', subtitle: 'مشاهده محیط مسابقه آزمایشی', accent: const Color(0xFFB88C72), onTap: () => context.go('/roles')),
                  const SizedBox(height: 26),
                  const _SectionHeading(title: 'راهنمای سریع', subtitle: 'قبل از شروع بازی'),
                  const SizedBox(height: 14),
                  const _TipCard(),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MafiaBottomNavigation(currentIndex: 0),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.surfaceAlt,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.accent.withValues(alpha: .45)),
          ),
          child: const Icon(Icons.person_rounded, color: AppTheme.accent, size: 27),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('خوش آمدی', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
              SizedBox(height: 3),
              Text('بازیکن مافیا', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        IconButton(
          tooltip: 'اعلان‌ها',
          onPressed: () {},
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.text),
        ),
      ],
    );
  }
}

class _WalletStrip extends StatelessWidget {
  const _WalletStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFF30333E)),
      ),
      child: Row(
        children: [
          const Icon(Icons.monetization_on_rounded, color: AppTheme.accent, size: 23),
          const SizedBox(width: 9),
          const Text('موجودی', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
          const Spacer(),
          const Text('۰', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(width: 4),
          const Text('سکه', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
          const SizedBox(width: 10),
          Container(width: 1, height: 22, color: const Color(0xFF393B45)),
          const SizedBox(width: 10),
          const Icon(Icons.add_circle_outline_rounded, color: AppTheme.accent, size: 20),
        ],
      ),
    );
  }
}

class _MainGameBanner extends StatelessWidget {
  const _MainGameBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFF79603B).withValues(alpha: .7)),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF44352B), Color(0xFF27232A), Color(0xFF191B24)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -8,
            top: 0,
            child: Icon(Icons.nights_stay_rounded, size: 116, color: Colors.white.withValues(alpha: .045)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text('MAFIA ONLINE', style: TextStyle(color: AppTheme.accent, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 15),
              const Text('شهر در سکوت است...', style: TextStyle(fontSize: 23, height: 1.5, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              const Text('نقش خودت را پیدا کن و وارد بازی شو', style: TextStyle(color: Color(0xFFC4BDB3), fontSize: 12, height: 1.8)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('شروع بازی', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    foregroundColor: const Color(0xFF211A12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
      ],
    );
  }
}

class _GameModeTile extends StatelessWidget {
  const _GameModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF30333E)),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(color: accent.withValues(alpha: .13), borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: AppTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF20232D),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF343744)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: AppTheme.accent, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'در هر مسابقه، به صحبت‌ها و رأی بازیکنان دقت کن. همکاری تیمی و استدلال درست، کلید پیروزی است.',
              style: TextStyle(color: Color(0xFFC5C7CE), fontSize: 12, height: 1.9),
            ),
          ),
        ],
      ),
    );
  }
}
