import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../data/room_controller.dart';

class RoomsScreen extends ConsumerWidget {
  const RoomsScreen({super.key});

  Future<void> _createRoom(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ساخت اتاق'),
        content: TextField(
          controller: titleController,
          autofocus: true,
          maxLength: 32,
          decoration: const InputDecoration(
            labelText: 'نام اتاق',
            hintText: 'مثلاً دورهمی دوستان',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () {
              final value = titleController.text.trim();
              if (value.isNotEmpty) Navigator.pop(dialogContext, value);
            },
            child: const Text('ایجاد'),
          ),
        ],
      ),
    );
    titleController.dispose();
    if (title == null || !context.mounted) return;
    final room = ref.read(roomControllerProvider.notifier).createRoom(title);
    if (context.mounted) context.push('/rooms/${room.id}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = ref.watch(roomControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('اتاق‌های بازی')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createRoom(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('ساخت اتاق'),
      ),
      body: rooms.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.meeting_room_outlined,
                        size: 54, color: AppTheme.accent),
                    const SizedBox(height: 14),
                    const Text('هنوز اتاقی نساخته‌ای', style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    const Text('برای شروع، یک اتاق آزمایشی بساز.',
                        style: TextStyle(color: AppTheme.muted)),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _createRoom(context, ref),
                      icon: const Icon(Icons.add),
                      label: const Text('ساخت اولین اتاق'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              children: [
                for (final room in rooms)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTheme.surfaceAlt,
                        child: Icon(Icons.groups, color: AppTheme.accent),
                      ),
                      title: Text(room.title),
                      subtitle: Text('${room.players.length} بازیکن • لابی'),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () => context.push('/rooms/${room.id}'),
                    ),
                  ),
              ],
            ),
    );
  }
}
