import 'dart:io';

import 'package:image_picker/image_picker.dart';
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
  String? _avatarPath;

  Future<void> _pickAvatar() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 1024);
    if (image != null && mounted) setState(() => _avatarPath = image.path);
  }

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
          child: widget.section == MafiaSection.profile
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: _CompactProfile(
                    displayName: _displayName,
                    username: _username,
                    bio: _bio,
                    avatarPath: _avatarPath,
                    referralCode: DemoPlayerState.instance.referralCode,
                    onEdit: _editProfile,
                    onPickAvatar: _pickAvatar,
                  ),
                )
              : ListView(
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
        MafiaSection.profile => [],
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

class _CompactProfile extends StatelessWidget {
  const _CompactProfile({
    required this.displayName, required this.username, required this.bio,
    required this.avatarPath, required this.referralCode,
    required this.onEdit, required this.onPickAvatar,
  });
  final String displayName, username, bio, referralCode;
  final String? avatarPath;
  final VoidCallback onEdit, onPickAvatar;

  @override
  Widget build(BuildContext context) {
    final player = DemoPlayerState.instance;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(clipBehavior: Clip.none, children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _gold, width: 3),
              boxShadow: [BoxShadow(color: _purple.withValues(alpha: .28), blurRadius: 22)],
            ),
            child: CircleAvatar(
              radius: 54,
              backgroundColor: const Color(0xFF382451),
              backgroundImage: avatarPath == null ? null : FileImage(File(avatarPath!)),
              child: avatarPath == null ? const Icon(Icons.person_rounded, size: 52, color: Colors.white70) : null,
            ),
          ),
          Positioned(
            bottom: 0, right: 0,
            child: Material(
              color: _purple,
              shape: const CircleBorder(side: BorderSide(color: _bg, width: 3)),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPickAvatar,
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(Icons.edit_rounded, size: 18, color: Colors.white),
                ),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Text(displayName, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text('@$username', style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 22),
        Material(
          color: _panel, borderRadius: BorderRadius.circular(15),
          child: InkWell(
            borderRadius: BorderRadius.circular(15), onTap: onEdit,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFF49345C)),
              ),
              child: Row(children: [
                const Icon(Icons.badge_outlined, color: _gold, size: 21),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('مشخصات کاربر', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(bio.isEmpty ? 'برای ویرایش لمس کن' : bio, maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ])),
                const Icon(Icons.edit_rounded, color: _purple, size: 19),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 13),
        AnimatedBuilder(
          animation: player,
          builder: (context, _) => Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF3D245C), Color(0xFF21172E)],
                begin: Alignment.topRight, end: Alignment.bottomLeft),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: _gold.withValues(alpha: .45)),
            ),
            child: Row(children: [
              const Icon(Icons.account_balance_wallet_rounded, color: _gold, size: 25),
              const SizedBox(width: 12),
              const Expanded(child: Text('کیف پول کاربر', style: TextStyle(fontWeight: FontWeight.w800))),
              Text('${player.coins} سکه',
                style: const TextStyle(color: _gold, fontWeight: FontWeight.w900, fontSize: 16)),
            ]),
          ),
        ),
        const SizedBox(height: 13),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _panel, borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFF49345C)),
          ),
          child: Row(children: [
            const Icon(Icons.card_giftcard_rounded, color: _purple, size: 22),
            const SizedBox(width: 11),
            const Expanded(child: Text('کد معرف', style: TextStyle(fontWeight: FontWeight.w800))),
            SelectableText(referralCode,
              style: const TextStyle(color: _gold, fontWeight: FontWeight.w900, letterSpacing: 1)),
          ]),
        ),
        const SizedBox(height: 15),
        const Text('نسخه آزمایشی • اطلاعات هنوز روی سرور ذخیره نمی‌شود',
          textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 10)),
      ],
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