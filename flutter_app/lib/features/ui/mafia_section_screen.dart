import '../demo/demo_player_state.dart';
import 'package:flutter/material.dart';
import '../store/mafia_store_content.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart' as animated;

const _bg = Color(0xFF0B0812);
const _panel = Color(0xFF171220);
const _purple = Color(0xFF9B5CFF);
const _gold = Color(0xFFFFD166);

enum MafiaSection { profile, friends, messenger, store, rankings, settings }

class MafiaSectionScreen extends StatefulWidget {
  const MafiaSectionScreen({super.key, required this.section});
  final MafiaSection section;

  @override
  State<MafiaSectionScreen> createState() => _MafiaSectionScreenState();
}

class _MafiaSectionScreenState extends State<MafiaSectionScreen> {
  String _displayName = DemoPlayerState.instance.displayName;
  String _username = DemoPlayerState.instance.username;
  String _bio = DemoPlayerState.instance.bio;

  @override
  void initState() {
    super.initState();
    DemoPlayerState.instance.addListener(_syncDemoProfile);
  }

  void _syncDemoProfile() {
    if (!mounted) return;
    setState(() {
      _displayName = DemoPlayerState.instance.displayName;
      _username = DemoPlayerState.instance.username;
      _bio = DemoPlayerState.instance.bio;
    });
  }

  @override
  void dispose() {
    DemoPlayerState.instance.removeListener(_syncDemoProfile);
    super.dispose();
  }

  String get title => switch (widget.section) {
        MafiaSection.profile => 'پروفایل بازیکن',
        MafiaSection.friends => 'دوستان',
        MafiaSection.messenger => 'پیام‌رسان',
        MafiaSection.store => 'فروشگاه',
        MafiaSection.rankings => 'رتبه‌بندی',
        MafiaSection.settings => 'تنظیمات',
      };

  animated.RiveIcon get riveIcon => switch (widget.section) {
        MafiaSection.profile => animated.RiveIcon.profile,
        MafiaSection.friends => animated.RiveIcon.profile2,
        MafiaSection.messenger => animated.RiveIcon.message,
        MafiaSection.store => animated.RiveIcon.cart,
        MafiaSection.rankings => animated.RiveIcon.star,
        MafiaSection.settings => animated.RiveIcon.settings,
      };

  String get subtitle => switch (widget.section) {
        MafiaSection.profile => 'ویرایش اطلاعات بازیکن',
        MafiaSection.friends => 'همراهان و بازیکنان آشنا',
        MafiaSection.messenger => 'گفت‌وگوهای شخصی',
        MafiaSection.store => 'فروشگاه آزمایشی آیتم‌ها',
        MafiaSection.rankings => 'جدول نمونه رتبه‌بندی',
        MafiaSection.settings => 'شخصی‌سازی تجربه بازی',
      };

  Future<void> _editProfile() async {
    final nameController = TextEditingController(text: _displayName);
    final usernameController = TextEditingController(text: _username);
    final bioController = TextEditingController(text: _bio);
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: _panel,
          title: const Text('ویرایش پروفایل'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: nameController,
                  maxLength: 32,
                  decoration: const InputDecoration(labelText: 'نام نمایشی'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'نام نمایشی را وارد کن'
                      : null,
                ),
                TextFormField(
                  controller: usernameController,
                  maxLength: 24,
                  decoration: const InputDecoration(labelText: 'نام کاربری'),
                  validator: (value) => value == null || !RegExp(r'^[A-Za-z0-9_]{3,24}$').hasMatch(value)
                      ? '۳ تا ۲۴ حرف انگلیسی، عدد یا زیرخط وارد کن'
                      : null,
                ),
                TextFormField(
                  controller: bioController,
                  maxLength: 180,
                  decoration: const InputDecoration(labelText: 'درباره من'),
                  maxLines: 3,
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('ذخیره آزمایشی'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) {
      DemoPlayerState.instance.updateProfile(
        name: nameController.text.trim(),
        user: usernameController.text.trim(),
        about: bioController.text.trim(),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تغییرات فقط در همین اجرای آزمایشی اعمال شد.')),
      );
    }
    nameController.dispose();
    usernameController.dispose();
    bioController.dispose();
  }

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
              ..._content(),
              const SizedBox(height: 12),
              const _PrototypeNote(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content() => switch (widget.section) {
        MafiaSection.profile => [
            _EditableProfileSummary(
              displayName: _displayName,
              username: _username,
              bio: _bio,
              selectedBadge: DemoPlayerState.instance.selectedBadge,
              selectedFrame: DemoPlayerState.instance.selectedFrame,
              onEdit: _editProfile,
            ),
            const SizedBox(height: 12),
            const _ProfileProgress(),
            const SizedBox(height: 12),
            _MetricGrid(items: [
              ('بازی‌ها', '${DemoPlayerState.instance.totalGames}', Icons.sports_esports_rounded),
              ('پیروزی‌ها', '${DemoPlayerState.instance.totalWins}', Icons.workspace_premium_rounded),
              ('امتیاز', '${DemoPlayerState.instance.totalPoints}', Icons.stars_rounded),
              ('سطح', '۱', Icons.trending_up_rounded),
            ]),
            const SizedBox(height: 16),
            const _SectionHeading(title: 'دستاوردها', subtitle: 'نشان‌های قابل دریافت در بازی'),
            const SizedBox(height: 10),
            const _AchievementStrip(),
            const SizedBox(height: 16),
            const _SectionHeading(title: 'مدیریت حساب', subtitle: 'امکانات تکمیلی در نسخه‌های بعدی'),
            const SizedBox(height: 10),
            const _SectionHeading(title: 'تاریخچه بازی‌ها', subtitle: 'سوابق نمونه برای آزمایش نمایش نتایج'),
            const SizedBox(height: 10),
            _HistoryPanel(records: DemoPlayerState.instance.gameHistory),
            const SizedBox(height: 16),
            const _SectionHeading(title: 'قاب و نشان پروفایل', subtitle: 'انتخاب از آیتم‌های آزمایشی خریداری‌شده'),
            const SizedBox(height: 10),
            const _ProfileCosmeticsPanel(),
          ],
        MafiaSection.friends => [
            const _SearchField(hint: 'جست‌وجوی بازیکن یا شناسه...'),
            const SizedBox(height: 12),
            const _EmptyPanel(icon: Icons.group_add_rounded, title: 'بخش دوستان هنوز فعال نیست', detail: 'این بخش پس از آماده‌شدن زیرساخت آنلاین راه‌اندازی می‌شود.'),
          ],
        MafiaSection.messenger => [
            const _EmptyPanel(icon: Icons.mark_chat_unread_rounded, title: 'پیام‌رسان هنوز فعال نیست', detail: 'برای پیام‌رسانی آنلاین ابتدا سرور و حساب کاربران لازم است.'),
          ],
        MafiaSection.store => [
            const MafiaStoreContent(),
          ],
        MafiaSection.rankings => [
            const _RankingPreview(),
          ],
        MafiaSection.settings => [
            const _EmptyPanel(icon: Icons.settings_outlined, title: 'تنظیمات تکمیلی در دست توسعه', detail: 'تنظیمات حساب و اعلان‌ها در مرحله بعد اضافه می‌شوند.'),
          ],
      };
}

class _EditableProfileSummary extends StatelessWidget {
  const _EditableProfileSummary({
    required this.displayName,
    required this.username,
    required this.bio,
    required this.selectedBadge,
    required this.selectedFrame,
    required this.onEdit,
  });
  final String displayName;
  final String username;
  final String bio;
  final String selectedBadge;
  final String selectedFrame;
  final VoidCallback onEdit;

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
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selectedFrame == 'قاب طلایی'
                  ? _gold
                  : selectedFrame == 'قاب سلطنتی'
                      ? _purple
                      : Colors.white54,
              width: 3,
            ),
          ),
          child: const CircleAvatar(
            backgroundColor: Color(0xFF382451),
            child: Icon(Icons.person_rounded, size: 36, color: Colors.white),
          ),
        ),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(displayName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('@$username', style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 5),
          Text('نشان: $selectedBadge', style: const TextStyle(color: _gold, fontSize: 10, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(bio.isEmpty ? 'بدون توضیحات' : bio,
            maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60, fontSize: 10)),
        ])),
      ]),
      const SizedBox(height: 15),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_rounded, size: 17),
          label: const Text('ویرایش اطلاعات پروفایل'),
        ),
      ),
      const Text('حالت آزمایشی: تغییرات هنوز روی سرور ذخیره نمی‌شوند.',
        style: TextStyle(color: _gold, fontSize: 10)),
    ]),
  );
}


class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel({required this.records});
  final List<DemoGameRecord> records;

  @override
  Widget build(BuildContext context) => Column(
    children: records.map((record) => Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF49345C)),
      ),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _purple.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.history_rounded, color: _gold),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(record.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
            const SizedBox(height: 4),
            Text('${record.date} • نقش: ${record.role}',
              style: const TextStyle(color: Colors.white54, fontSize: 10)),
            const SizedBox(height: 3),
            Text(record.result, style: const TextStyle(color: Colors.white70, fontSize: 10)),
          ],
        )),
        Text('+ ${record.points}',
          style: const TextStyle(color: _gold, fontWeight: FontWeight.w900, fontSize: 11)),
      ]),
    )).toList(),
  );
}

class _ProfileCosmeticsPanel extends StatelessWidget {
  const _ProfileCosmeticsPanel();

  static const frames = <(String, String)>[
    ('frame_classic', 'قاب کلاسیک'),
    ('frame_gold', 'قاب طلایی'),
    ('frame_purple', 'قاب سلطنتی'),
  ];
  static const badges = <(String, String)>[
    ('badge_newcomer', 'تازه‌وارد'),
    ('badge_veteran', 'کهنه‌کار'),
    ('badge_detective', 'کارآگاه'),
  ];

  @override
  Widget build(BuildContext context) {
    final player = DemoPlayerState.instance;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFF49345C)),
      ),
      child: AnimatedBuilder(
        animation: player,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('قاب‌های من', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(spacing: 7, runSpacing: 7, children: frames.where((item) => player.ownedItems.contains(item.$1)).map((item) =>
              ChoiceChip(
                label: Text(item.$2),
                selected: player.selectedFrame == item.$2,
                onSelected: (_) => player.equipFrame(item.$1, item.$2),
                selectedColor: _purple.withValues(alpha: .3),
                side: BorderSide(color: player.selectedFrame == item.$2 ? _gold : const Color(0xFF49345C)),
              ),
            ).toList()),
            const SizedBox(height: 15),
            const Text('نشان‌های من', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(spacing: 7, runSpacing: 7, children: badges.where((item) => player.ownedItems.contains(item.$1)).map((item) =>
              ChoiceChip(
                label: Text(item.$2),
                selected: player.selectedBadge == item.$2,
                onSelected: (_) => player.equipBadge(item.$1, item.$2),
                selectedColor: _purple.withValues(alpha: .3),
                side: BorderSide(color: player.selectedBadge == item.$2 ? _gold : const Color(0xFF49345C)),
              ),
            ).toList()),
            const SizedBox(height: 9),
            const Text('برای آزمایش، قاب و نشان‌های جدید را از فروشگاه تهیه کن.',
              style: TextStyle(color: Colors.white54, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _RankingPreview extends StatelessWidget {
  const _RankingPreview();

  static const players = <(String, int, int)>[
    ('Shadow', 2480, 31),
    ('Detective', 2210, 27),
    ('NightWolf', 1980, 23),
    ('MafiaKing', 1760, 19),
    ('Silent', 1540, 16),
    ('بازیکن آزمایشی', 1200, 12),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _MetricGrid(items: [
        ('رتبه نمونه شما', '۶', Icons.military_tech_rounded),
        ('امتیاز نمونه', '۱۲۰۰', Icons.stars_rounded),
      ]),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: _purple.withValues(alpha: .35)),
        ),
        child: const Row(children: [
          Icon(Icons.science_outlined, color: _gold),
          SizedBox(width: 9),
          Expanded(child: Text(
            'این جدول فقط برای آزمایش ظاهر و عملکرد رتبه‌بندی است؛ بازیکنان و امتیازها ساختگی‌اند.',
            style: TextStyle(color: Colors.white70, fontSize: 10, height: 1.5),
          )),
        ]),
      ),
      const SizedBox(height: 12),
      ...List.generate(players.length, (index) {
        final player = players[index];
        final isCurrent = index == players.length - 1;
        return Container(
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: _panel,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isCurrent ? _gold.withValues(alpha: .55) : const Color(0xFF49345C)),
          ),
          child: Row(children: [
            SizedBox(
              width: 30,
              child: Text('${index + 1}', textAlign: TextAlign.center,
                style: TextStyle(color: index < 3 ? _gold : Colors.white60, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 9),
            CircleAvatar(
              radius: 19,
              backgroundColor: const Color(0xFF382451),
              child: Icon(index == 0 ? Icons.workspace_premium_rounded : Icons.person_rounded,
                color: index < 3 ? _gold : Colors.white70, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(player.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              Text('${player.$3} پیروزی نمونه', style: const TextStyle(color: Colors.white54, fontSize: 10)),
            ])),
            Text('${player.$2} امتیاز', style: const TextStyle(color: _gold, fontWeight: FontWeight.w800, fontSize: 11)),
          ]),
        );
      }),
    ],
  );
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

class _PrototypeNote extends StatelessWidget {
  const _PrototypeNote();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Text('نمایش آزمایشی رابط کاربری • اطلاعات حساب و امکانات آنلاین هنوز به سرور متصل نیستند.',
      textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.5)),
  );
}