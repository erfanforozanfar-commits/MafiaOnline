import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/mafia_bottom_navigation.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _nickname = 'بازیکن مافیا';
  bool _soundEnabled = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nickname = prefs.getString('profile_nickname') ?? _nickname;
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _loading = false;
    });
  }

  Future<void> _editNickname() async {
    final controller = TextEditingController(text: _nickname);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تغییر نام نمایشی'),
        content: TextField(controller: controller, maxLength: 20, decoration: const InputDecoration(labelText: 'نام بازیکن')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('لغو')),
          FilledButton(onPressed: () { if (controller.text.trim().isNotEmpty) Navigator.pop(context, controller.text.trim()); }, child: const Text('ذخیره')),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_nickname', value);
    if (mounted) setState(() => _nickname = value);
  }

  Future<void> _toggleSound(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_enabled', value);
    if (mounted) setState(() => _soundEnabled = value);
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(3, 22, 3, 10),
    child: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('پروفایل من'), centerTitle: false),
      bottomNavigationBar: const MafiaBottomNavigation(currentIndex: 3),
      body: _loading ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF49382A), Color(0xFF24212A), Color(0xFF191B23)]),
              border: Border.all(color: AppTheme.accent.withValues(alpha: .4)),
            ),
            child: Column(children: [
              Container(width: 88, height: 88, decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.surfaceAlt, border: Border.all(color: AppTheme.accent, width: 2)), child: const Icon(Icons.person_rounded, size: 48, color: AppTheme.accent)),
              const SizedBox(height: 13),
              Text(_nickname, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              const Text('عضو شهر مافیا', style: TextStyle(color: Color(0xFFD1C4AE), fontSize: 11)),
              const SizedBox(height: 15),
              OutlinedButton.icon(onPressed: _editNickname, icon: const Icon(Icons.edit_outlined, size: 17), label: const Text('ویرایش نام'), style: OutlinedButton.styleFrom(foregroundColor: AppTheme.accent, side: BorderSide(color: AppTheme.accent.withValues(alpha: .5)))),
            ]),
          ),
          _sectionTitle('حساب کاربری'),
          Container(
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF30333E))),
            child: const Column(children: [
              ListTile(leading: Icon(Icons.badge_outlined, color: AppTheme.accent), title: Text('شناسه بازیکن'), subtitle: Text('پس از اتصال حساب نمایش داده می‌شود')),
              Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(leading: Icon(Icons.emoji_events_outlined, color: AppTheme.accent), title: Text('آمار و افتخارات'), subtitle: Text('در نسخه‌های بعدی فعال می‌شود')),
            ]),
          ),
          _sectionTitle('تنظیمات'),
          Container(
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF30333E))),
            child: SwitchListTile(
              value: _soundEnabled,
              onChanged: _toggleSound,
              secondary: const Icon(Icons.volume_up_outlined, color: AppTheme.accent),
              title: const Text('صدای برنامه'),
              subtitle: const Text('تنظیم ذخیره‌شده روی این دستگاه'),
            ),
          ),
          _sectionTitle('درباره'),
          Container(
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF30333E))),
            child: const ListTile(leading: Icon(Icons.shield_outlined, color: AppTheme.accent), title: Text('مافیا آنلاین'), subtitle: Text('نسخه آزمایشی Flutter و Dart')),
          ),
        ],
      ),
    );
  }
}
