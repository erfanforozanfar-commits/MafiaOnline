import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_theme.dart';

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
        content: TextField(
          controller: controller,
          maxLength: 20,
          decoration: const InputDecoration(labelText: 'نام بازیکن'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('لغو')),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('ذخیره'),
          ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('پروفایل و تنظیمات')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 42,
                          backgroundColor: AppTheme.surfaceAlt,
                          child: Icon(Icons.person, size: 44, color: AppTheme.accent),
                        ),
                        const SizedBox(height: 12),
                        Text(_nickname, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        const Text('حساب محلی آزمایشی', style: TextStyle(color: AppTheme.muted)),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: _editNickname,
                          icon: const Icon(Icons.edit),
                          label: const Text('ویرایش نام'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Card(
                  child: SwitchListTile(
                    value: _soundEnabled,
                    onChanged: _toggleSound,
                    secondary: const Icon(Icons.volume_up_outlined, color: AppTheme.accent),
                    title: const Text('صدای برنامه'),
                    subtitle: const Text('ذخیره تنظیم روی همین دستگاه'),
                  ),
                ),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.info_outline, color: AppTheme.accent),
                    title: Text('درباره برنامه'),
                    subtitle: Text('Mafia Online • نسخه آزمایشی Flutter'),
                  ),
                ),
              ],
            ),
    );
  }
}
