import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('اتاق‌های بازی')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FilledButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('ساخت اتاق'),
                  content: const Text('فرم ساخت اتاق در مرحله بعد به موتور بازی متصل می‌شود.'),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('متوجه شدم'))],
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('ساخت اتاق جدید'),
            ),
            const SizedBox(height: 18),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(Icons.meeting_room_outlined, color: AppTheme.accent),
                    SizedBox(width: 12),
                    Expanded(child: Text('اتاق‌های عمومی پس از اتصال سرویس آنلاین اینجا نمایش داده می‌شوند.')),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
