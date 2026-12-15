import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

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
        content: TextField(
          controller: controller,
          maxLength: 20,
          decoration: const InputDecoration(labelText: 'نام نمایشی دوست'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('لغو')),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('ارسال درخواست آزمایشی'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !mounted) return;
    setState(() => _requests.add(name));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دوستان')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addFriend,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('افزودن دوست'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.people_outline, color: AppTheme.accent),
              title: const Text('دوستان من'),
              subtitle: Text('${_friends.length} دوست'),
            ),
          ),
          if (_friends.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('هنوز دوستی اضافه نشده است.', textAlign: TextAlign.center),
            ),
          for (final friend in _friends)
            Card(child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(friend),
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            )),
          const SizedBox(height: 20),
          Text('درخواست‌های آزمایشی', style: Theme.of(context).textTheme.titleMedium),
          if (_requests.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('درخواستی وجود ندارد.', style: TextStyle(color: AppTheme.muted)),
            ),
          for (final request in _requests)
            Card(
              child: ListTile(
                title: Text(request),
                leading: const Icon(Icons.person_add_alt, color: AppTheme.accent),
                trailing: Wrap(
                  spacing: 4,
                  children: [
                    IconButton(
                      tooltip: 'پذیرفتن',
                      onPressed: () => setState(() {
                        _requests.remove(request);
                        _friends.add(request);
                      }),
                      icon: const Icon(Icons.check, color: Colors.green),
                    ),
                    IconButton(
                      tooltip: 'رد کردن',
                      onPressed: () => setState(() => _requests.remove(request)),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'این فهرست فقط نمونه محلی است و هنوز با حساب‌های دیگر یا سرور همگام نمی‌شود.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}
