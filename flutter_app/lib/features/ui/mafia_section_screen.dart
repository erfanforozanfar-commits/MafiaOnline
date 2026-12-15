import 'package:flutter/material.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart' as animated;

const _bg = Color(0xFF0B0812);
const _panel = Color(0xFF171220);
const _purple = Color(0xFF9B5CFF);
const _gold = Color(0xFFFFD166);

enum MafiaSection { profile, friends, messenger, store, rankings, settings }

class MafiaSectionScreen extends StatelessWidget {
  const MafiaSectionScreen({super.key, required this.section});
  final MafiaSection section;

  String get title => switch (section) {
        MafiaSection.profile => 'پروفایل بازیکن',
        MafiaSection.friends => 'دوستان',
        MafiaSection.messenger => 'پیام‌رسان',
        MafiaSection.store => 'فروشگاه',
        MafiaSection.rankings => 'رتبه‌بندی',
        MafiaSection.settings => 'تنظیمات',
      };

  animated.RiveIcon get riveIcon => switch (section) {
        MafiaSection.profile => animated.RiveIcon.profile,
        MafiaSection.friends => animated.RiveIcon.profile2,
        MafiaSection.messenger => animated.RiveIcon.message,
        MafiaSection.store => animated.RiveIcon.cart,
        MafiaSection.rankings => animated.RiveIcon.star,
        MafiaSection.settings => animated.RiveIcon.settings,
      };

  String get subtitle => switch (section) {
        MafiaSection.profile => 'هویت و پیشرفت بازیکن',
        MafiaSection.friends => 'همراهان و بازیکنان آشنا',
        MafiaSection.messenger => 'گفت‌وگوهای شخصی',
        MafiaSection.store => 'ظاهر و آیتم‌های بازی',
        MafiaSection.rankings => 'جدول افتخارات بازیکنان',
        MafiaSection.settings => 'شخصی‌سازی تجربه بازی',
      };

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _SectionBanner(title: title, subtitle: subtitle, riveIcon: riveIcon),
              const SizedBox(height: 18),
              ..._content(context),
              const SizedBox(height: 12),
              const _PrototypeNote(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context) => switch (section) {
        MafiaSection.profile => [
            const _ProfileSummary(),
            const SizedBox(height: 12),
            const _ProfileProgress(),
            const SizedBox(height: 12),
            const _MetricGrid(items: [
              ('بازی‌ها', '۰', Icons.sports_esports_rounded),
              ('پیروزی‌ها', '۰', Icons.workspace_premium_rounded),
              ('امتیاز', '۰', Icons.stars_rounded),
              ('سطح', '۱', Icons.trending_up_rounded),
            ]),
            const SizedBox(height: 16),
            const _SectionHeading(title: 'دستاوردها', subtitle: 'نشان‌های قابل دریافت در بازی'),
            const SizedBox(height: 10),
            const _AchievementStrip(),
            const SizedBox(height: 16),
            const _SectionHeading(title: 'مدیریت حساب', subtitle: 'شخصی‌سازی هویت بازیکن'),
            const SizedBox(height: 10),
            const _ActionRow(icon: Icons.edit_rounded, title: 'ویرایش پروفایل', detail: 'نام نمایشی و تصویر حساب'),
            const _ActionRow(icon: Icons.history_rounded, title: 'تاریخچه بازی‌ها', detail: 'نتایج و عملکرد مسابقه‌ها'),
            const _ActionRow(icon: Icons.workspace_premium_rounded, title: 'قاب و نشان پروفایل', detail: 'نمایش افتخارات روی حساب'),
          ],
        MafiaSection.friends => [
            const _SearchField(hint: 'جست‌وجوی بازیکن یا شناسه...'),
            const SizedBox(height: 12),
            const _EmptyPanel(icon: Icons.group_add_rounded, title: 'هنوز دوستی اضافه نشده', detail: 'بعداً می‌توانی دوستانت را پیدا و دعوت کنی.'),
            const _ActionRow(icon: Icons.person_add_alt_1_rounded, title: 'افزودن دوست', detail: 'جست‌وجو با شناسه بازیکن'),
          ],
        MafiaSection.messenger => [
            const _SearchField(hint: 'جست‌وجوی گفت‌وگو...'),
            const SizedBox(height: 12),
            const _EmptyPanel(icon: Icons.mark_chat_unread_rounded, title: 'صندوق پیام خالی است', detail: 'گفت‌وگوهای شخصی در این بخش نمایش داده می‌شوند.'),
          ],
        MafiaSection.store => [
            const _WalletCard(),
            const SizedBox(height: 12),
            const _MetricGrid(items: [
              ('آواتار', 'نمایه‌ها', Icons.account_circle_rounded),
              ('قاب', 'قاب پروفایل', Icons.crop_square_rounded),
              ('استیکر', 'مجموعه‌ها', Icons.emoji_emotions_rounded),
              ('هدیه', 'آیتم‌ها', Icons.card_giftcard_rounded),
            ]),
            const SizedBox(height: 12),
            const _EmptyPanel(icon: Icons.shopping_bag_outlined, title: 'فروشگاه در حال آماده‌سازی', detail: 'آیتم‌ها و قیمت‌ها پس از اتصال سیستم فروش نمایش داده می‌شوند.'),
          ],
        MafiaSection.rankings => [
            const _MetricGrid(items: [
              ('رتبه شما', '—', Icons.military_tech_rounded),
              ('امتیاز', '۰', Icons.stars_rounded),
            ]),
            const SizedBox(height: 12),
            const _EmptyPanel(icon: Icons.leaderboard_rounded, title: 'جدول رتبه‌بندی هنوز خالی است', detail: 'پس از راه‌اندازی حساب‌ها و ثبت نتایج بازی تکمیل می‌شود.'),
          ],
        MafiaSection.settings => [
            const _ActionRow(icon: Icons.notifications_none_rounded, title: 'اعلان‌ها', detail: 'مدیریت اعلان‌های برنامه'),
            const _ActionRow(icon: Icons.volume_up_rounded, title: 'صدا و گفتگو', detail: 'تنظیمات صدا و میکروفون'),
            const _ActionRow(icon: Icons.palette_outlined, title: 'نمایش و ظاهر', detail: 'پوسته تیره و رنگ‌بندی'),
            const _ActionRow(icon: Icons.lock_outline_rounded, title: 'حریم خصوصی', detail: 'کنترل‌های امنیت حساب'),
          ],
      };
}

class _SectionBanner extends StatelessWidget {
  const _SectionBanner({required this.title, required this.subtitle, required this.riveIcon});
  final String title;
  final String subtitle;
  final animated.RiveIcon riveIcon;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .94, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF51258A), Color(0xFF241532), Color(0xFF171020)],
          ),
          border: Border.all(color: _purple.withValues(alpha: .38)),
        ),
        child: Row(children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .09),
              borderRadius: BorderRadius.circular(17),
            ),
            child: animated.RiveAnimatedIcon(
              riveIcon: riveIcon,
              width: 29,
              height: 29,
              color: _gold,
              strokeWidth: 2.5,
              loopAnimation: true,
              semanticLabel: title,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
          const Icon(Icons.auto_awesome, color: _gold, size: 19),
        ]),
      ),
    );
  }
}


class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(23),
      gradient: const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xFF4A2774), Color(0xFF241632), Color(0xFF171220)],
      ),
      border: Border.all(color: _gold.withValues(alpha: .32)),
      boxShadow: [BoxShadow(color: _purple.withValues(alpha: .12), blurRadius: 24, offset: const Offset(0, 9))],
    ),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Stack(alignment: Alignment.center, children: [
          CircleAvatar(radius: 37, backgroundColor: _gold, child: CircleAvatar(radius: 33, backgroundColor: Color(0xFF382451), child: Icon(Icons.person_rounded, size: 39, color: Colors.white))),
          Positioned(bottom: 0, right: 0, child: CircleAvatar(radius: 9, backgroundColor: Color(0xFF35C98A), child: Icon(Icons.check, size: 11, color: Colors.black))),
        ]),
        SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('بازیکن مهمان', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          SizedBox(height: 5),
          Text('شناسه: هنوز ثبت نشده', style: TextStyle(color: Colors.white70, fontSize: 11)),
          SizedBox(height: 8),
          Row(children: [
            Icon(Icons.military_tech_rounded, color: _gold, size: 15),
            SizedBox(width: 4),
            Text('تازه‌وارد', style: TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        ])),
        Icon(Icons.verified_user_outlined, color: _gold, size: 22),
      ]),
      SizedBox(height: 17),
      Divider(color: Color(0x554F3A63), height: 1),
      SizedBox(height: 12),
      Row(children: [
        Icon(Icons.shield_outlined, color: Color(0xFFD8B8FF), size: 16),
        SizedBox(width: 7),
        Expanded(child: Text('پروفایل بازیکن مافیا آنلاین', style: TextStyle(color: Colors.white70, fontSize: 11))),
        Text('سطح ۱', style: TextStyle(color: _gold, fontWeight: FontWeight.w800, fontSize: 11)),
      ]),
    ]),
  );
}

class _ProfileProgress extends StatelessWidget {
  const _ProfileProgress();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF38264F))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Expanded(child: Text('پیشرفت سطح', style: TextStyle(fontWeight: FontWeight.w800))),
        Text('۰ / ۱۰۰ XP', style: TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 11),
      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: const LinearProgressIndicator(value: .04, minHeight: 8, backgroundColor: Color(0xFF30223E), valueColor: AlwaysStoppedAnimation<Color>(_purple)),
      ),
      const SizedBox(height: 8),
      const Text('با شرکت در بازی‌ها تجربه کسب کن و سطح خودت را بالا ببر.', style: TextStyle(color: Colors.white54, fontSize: 10)),
    ]),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10)),
    ])),
    const Icon(Icons.auto_awesome, color: _gold, size: 17),
  ]);
}

class _AchievementStrip extends StatelessWidget {
  const _AchievementStrip();
  @override
  Widget build(BuildContext context) => const Row(children: [
    Expanded(child: _AchievementBadge(icon: Icons.waving_hand_rounded, title: 'خوش‌آمد', detail: 'شروع مسیر')),
    SizedBox(width: 8),
    Expanded(child: _AchievementBadge(icon: Icons.groups_rounded, title: 'هم‌تیمی', detail: 'بازی گروهی')),
    SizedBox(width: 8),
    Expanded(child: _AchievementBadge(icon: Icons.visibility_rounded, title: 'ناظر', detail: 'تماشای بازی')),
  ]);
}

class _AchievementBadge extends StatelessWidget {
  const _AchievementBadge({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF453052))),
    child: Column(children: [
      Icon(icon, color: _gold, size: 24),
      const SizedBox(height: 7),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 10)),
      const SizedBox(height: 3),
      Text(detail, style: const TextStyle(color: Colors.white54, fontSize: 9)),
    ]),
  );
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.items});
  final List<(String, String, IconData)> items;
  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 9,
    crossAxisSpacing: 9,
    childAspectRatio: 2.45,
    children: items.map((item) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [Color(0xFF21182D), Color(0xFF15101D)]),
        border: Border.all(color: const Color(0xFF49345C)),
        boxShadow: [BoxShadow(color: _purple.withValues(alpha: .06), blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Row(children: [
        Container(
          width: 35, height: 35,
          decoration: BoxDecoration(color: _purple.withValues(alpha: .15), borderRadius: BorderRadius.circular(11)),
          child: Icon(item.$3, color: const Color(0xFFD4B1F4), size: 21),
        ),
        const SizedBox(width: 9),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.$1, style: const TextStyle(color: Colors.white54, fontSize: 10)),
          Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        ])),
      ]),
    )).toList(),
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(17),
      gradient: const LinearGradient(colors: [Color(0xFF21182D), Color(0xFF15101D)]),
      border: Border.all(color: const Color(0xFF49345C)),
      boxShadow: [BoxShadow(color: _purple.withValues(alpha: .05), blurRadius: 12, offset: const Offset(0, 4))],
    ),
    child: Row(children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: _purple.withValues(alpha: .15), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: const Color(0xFFD4B1F4)),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(detail, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ])),
      const Icon(Icons.chevron_left_rounded, color: Colors.white38),
    ]),
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint});
  final String hint;
  @override
  Widget build(BuildContext context) => TextField(
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.search_rounded),
      filled: true,
      fillColor: _panel,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
    ),
  );
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 27),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(colors: [Color(0xFF21182D), Color(0xFF15101D)]),
      border: Border.all(color: const Color(0xFF49345C)),
    ),
    child: Column(children: [
      Icon(icon, color: const Color(0xFFD4B1F4), size: 34),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(detail, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.6)),
    ]),
  );
}

class _WalletCard extends StatelessWidget {
  const _WalletCard();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), gradient: const LinearGradient(colors: [Color(0xFF3B2850), Color(0xFF21162D)]), border: Border.all(color: _gold.withValues(alpha: .35))),
    child: const Row(children: [
      Icon(Icons.monetization_on_rounded, color: _gold, size: 30),
      SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('موجودی آزمایشی', style: TextStyle(color: Colors.white70, fontSize: 11)),
        Text('۵۰۰ سکه', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      ])),
      Text('دمو', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
    ]),
  );
}

class _PrototypeNote extends StatelessWidget {
  const _PrototypeNote();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Text('نمایش آزمایشی رابط کاربری • اطلاعات حساب و امکانات آنلاین هنوز به سرور متصل نیستند.',
      textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.5)),
  );
}
