import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/mafia_bottom_navigation.dart';

class SocialScreen extends StatefulWidget {
  const SocialScreen({super.key});

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> {
  final List<String> _friends = [];
  final List<String> _requests = [];

  Future<void> _addFriend() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('افزودن دوست'),
        content: TextField(controller: controller, maxLength: 20, decoration: const InputDecoration(labelText: 'نام نمایشی دوست')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('لغو')),
          FilledButton(onPressed: () { if (controller.text.trim().isNotEmpty) Navigator.pop(context, controller.text.trim()); }, child: const Text('ارسال درخواست')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !mounted) return;
    setState(() => _requests.add(name));
  }

  Widget _emptyState(IconData icon, String title, String subtitle) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Column(children: [
      Icon(icon, size: 34, color: AppTheme.muted),
      const SizedBox(height: 8),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دوستان و گروه‌ها')),
      bottomNavigationBar: const MafiaBottomNavigation(currentIndex: 2),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addFriend,
        backgroundColor: AppTheme.accent,
        foregroundColor: const Color(0xFF211A12),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('افزودن دوست', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFF283747), Color(0xFF1B202B)]), border: Border.all(color: const Color(0xFF456075))),
            child: Row(children: [
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('بازی با رفقا جذاب‌تره', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text('دوستانت را پیدا کن و برای مسابقه دعوتشان کن.', style: TextStyle(color: Color(0xFFC5D0D9), fontSize: 11, height: 1.7)),
              ])),
              const Icon(Icons.diversity_3_rounded, color: Color(0xFF8DB7D0), size: 48),
            ]),
          ),
          const SizedBox(height: 22),
          Row(children: [const Expanded(child: Text('دوستان من', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900))), Text('${_friends.length} نفر', style: const TextStyle(color: AppTheme.muted, fontSize: 11))]),
          const SizedBox(height: 10),
          if (_friends.isEmpty)
            Container(decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF30333E))), child: _emptyState(Icons.people_outline_rounded, 'هنوز دوستی اضافه نکرده‌ای', 'از دکمه افزودن دوست شروع کن.'))
          else
            ..._friends.map((friend) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF30333E))),
              child: ListTile(leading: const CircleAvatar(backgroundColor: AppTheme.surfaceAlt, child: Icon(Icons.person, color: AppTheme.accent)), title: Text(friend), subtitle: const Text('دوست شما', style: TextStyle(color: AppTheme.muted, fontSize: 10)), trailing: const Icon(Icons.more_horiz, color: AppTheme.muted)),
            )),
          const SizedBox(height: 18),
          Row(children: [const Expanded(child: Text('درخواست‌های دوستی', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900))), if (_requests.isNotEmpty) Text('${_requests.length} درخواست', style: const TextStyle(color: AppTheme.accent, fontSize: 10))]),
          const SizedBox(height: 10),
          if (_requests.isEmpty)
            Container(decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF30333E))), child: _emptyState(Icons.mark_email_unread_outlined, 'درخواست جدیدی نداری', 'درخواست‌های دوستی اینجا نمایش داده می‌شوند.'))
          else
            ..._requests.map((request) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF30333E))),
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_add_alt_1, color: AppTheme.accent)),
                title: Text(request),
                trailing: Wrap(spacing: 0, children: [
                  IconButton(tooltip: 'پذیرفتن', onPressed: () => setState(() { _requests.remove(request); _friends.add(request); }), icon: const Icon(Icons.check_circle, color: Color(0xFF62C68A))),
                  IconButton(tooltip: 'رد کردن', onPressed: () => setState(() => _requests.remove(request)), icon: const Icon(Icons.cancel_outlined, color: AppTheme.muted)),
                ]),
              ),
            )),
          const SizedBox(height: 15),
          const Text('این بخش فعلاً محلی و آزمایشی است و هنوز درخواست‌ها با کاربران دیگر همگام نمی‌شوند.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 10, height: 1.7)),
        ],
      ),
    );
  }
}
