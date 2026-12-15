import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;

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

  IconData get icon => switch (section) {
        MafiaSection.profile => Icons.person_rounded,
        MafiaSection.friends => Icons.people_alt_rounded,
        MafiaSection.messenger => Icons.forum_rounded,
        MafiaSection.store => Icons.storefront_rounded,
        MafiaSection.rankings => Icons.emoji_events_rounded,
        MafiaSection.settings => Icons.settings_rounded,
      };

  String? get riveAsset => switch (section) {
        MafiaSection.profile => 'assets/rive/profile.riv',
        MafiaSection.friends => 'assets/rive/friends.riv',
        MafiaSection.messenger => 'assets/rive/messenger.riv',
        MafiaSection.store => 'assets/rive/store.riv',
        MafiaSection.settings => 'assets/rive/settings.riv',
        MafiaSection.rankings => null,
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
              _SectionBanner(icon: icon, title: title, subtitle: subtitle, riveAsset: riveAsset),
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
            const _MetricGrid(items: [
              ('بازی‌ها', '۰', Icons.sports_esports_rounded),
              ('پیروزی‌ها', '۰', Icons.workspace_premium_rounded),
              ('امتیاز', '۰', Icons.stars_rounded),
              ('سطح', '۱', Icons.trending_up_rounded),
            ]),
            const SizedBox(height: 12),
            const _ActionRow(icon: Icons.edit_rounded, title: 'ویرایش پروفایل', detail: 'نام نمایشی و تصویر حساب'),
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
  const _SectionBanner({required this.icon, required this.title, required this.subtitle, required this.riveAsset});
  final IconData icon;
  final String title;
  final String subtitle;
  final String? riveAsset;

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
            child: riveAsset == null
                ? Icon(icon, color: _gold, size: 29)
                : _RiveSectionAnimation(assetPath: riveAsset!, fallbackIcon: icon),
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


/// Loads a dedicated Rive animation for each supported section.
/// Until its .riv file is exported and added to assets/rive, it displays
/// a graceful Flutter icon fallback and keeps the page fully usable.
class _RiveSectionAnimation extends StatefulWidget {
  const _RiveSectionAnimation({
    required this.assetPath,
    required this.fallbackIcon,
  });

  final String assetPath;
  final IconData fallbackIcon;

  @override
  State<_RiveSectionAnimation> createState() => _RiveSectionAnimationState();
}

class _RiveSectionAnimationState extends State<_RiveSectionAnimation> {
  rive.FileLoader? _loader;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final file = await rive.File.asset(
        widget.assetPath,
        riveFactory: rive.Factory.rive,
      );
      if (!mounted || file == null) return;
      final loader = rive.FileLoader.fromFile(
        file,
        riveFactory: rive.Factory.rive,
      );
      setState(() => _loader = loader);
    } catch (_) {
      // The matching animation is not exported yet; use the Flutter fallback.
    }
  }

  @override
  void didUpdateWidget(covariant _RiveSectionAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _loader?.dispose();
      _loader = null;
      _load();
    }
  }

  @override
  void dispose() {
    _loader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loader = _loader;
    if (loader == null) {
      return Icon(widget.fallbackIcon, color: _gold, size: 29);
    }
    return rive.RiveWidgetBuilder(
      fileLoader: loader,
      artboardSelector: rive.ArtboardSelector.byIndex(0),
      stateMachineSelector: rive.StateMachineSelector.byDefault(),
      dataBind: rive.DataBind.auto(),
      builder: (context, state) => switch (state) {
        rive.RiveLoading() => Icon(widget.fallbackIcon, color: _gold, size: 29),
        rive.RiveFailed() => Icon(widget.fallbackIcon, color: _gold, size: 29),
        rive.RiveLoaded() => rive.RiveWidget(
            controller: state.controller,
            fit: rive.Fit.contain,
          ),
      },
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFF38264F))),
    child: const Row(children: [
      CircleAvatar(radius: 29, backgroundColor: Color(0xFF382451), child: Icon(Icons.person, size: 30, color: Colors.white)),
      SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('بازیکن مهمان', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        SizedBox(height: 4),
        Text('شناسه: هنوز ثبت نشده', style: TextStyle(color: Colors.white54, fontSize: 11)),
      ])),
      Icon(Icons.verified_user_outlined, color: _gold),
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
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF30223E))),
      child: Row(children: [
        Icon(item.$3, color: const Color(0xFFD4B1F4), size: 21),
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
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF30223E))),
    child: Row(children: [
      Icon(icon, color: const Color(0xFFD4B1F4)),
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
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF30223E))),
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
