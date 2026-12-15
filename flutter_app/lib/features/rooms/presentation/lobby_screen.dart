import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../game/domain/game_models.dart';
import '../data/room_controller.dart';

class LobbyScreen extends ConsumerWidget {
  const LobbyScreen({required this.roomId, super.key});

  final String roomId;

  Future<void> _addDemoPlayer(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('افزودن بازیکن آزمایشی'),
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
            child: const Text('افزودن'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null) return;
    try {
      ref.read(roomControllerProvider.notifier).joinRoom(roomId, name);
    } on GameRuleException catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  void _run(BuildContext context, VoidCallback action) {
    try {
      action();
    } on GameRuleException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  String _phaseName(GamePhase phase) => switch (phase) {
        GamePhase.lobby => 'لابی',
        GamePhase.night => 'شب',
        GamePhase.dayDiscussion => 'گفت‌وگوی روز',
        GamePhase.dayVoting => 'رأی‌گیری',
        GamePhase.finished => 'پایان بازی',
      };

  String _roleName(MafiaRole? role) => switch (role) {
        MafiaRole.citizen => 'شهروند',
        MafiaRole.mafia => 'مافیا',
        MafiaRole.detective => 'کارآگاه',
        MafiaRole.doctor => 'دکتر',
        null => 'تعیین نشده',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = ref.watch(roomControllerProvider).where((r) => r.id == roomId).firstOrNull;
    if (room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('اتاق بازی')),
        body: const Center(child: Text('اتاق پیدا نشد.')),
      );
    }
    final notifier = ref.read(roomControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(room.title)),
      floatingActionButton: room.phase == GamePhase.lobby
          ? FloatingActionButton.extended(
              onPressed: () => _addDemoPlayer(context, ref),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('افزودن بازیکن آزمایشی'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(Icons.groups_rounded, size: 42, color: AppTheme.accent),
                  const SizedBox(height: 8),
                  Text(room.title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 5),
                  Text('${room.players.length} بازیکن • مرحله: ${_phaseName(room.phase)}'),
                  if (room.round > 0) Text('دور ${room.round}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('بازیکنان', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final player in room.players)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.surfaceAlt,
                  child: Icon(player.isHost ? Icons.star : Icons.person, color: AppTheme.accent),
                ),
                title: Text(player.displayName),
                subtitle: Text(player.isHost ? 'میزبان' : (player.isAlive ? 'زنده' : 'حذف‌شده')),
                trailing: room.phase == GamePhase.lobby && !player.isHost
                    ? TextButton(
                        onPressed: () => _run(context, () => notifier.setReady(
                          roomId, player.id, !player.isReady,
                        )),
                        child: Text(player.isReady ? 'لغو آمادگی' : 'آماده‌ام'),
                      )
                    : room.phase == GamePhase.lobby
                        ? const Text('میزبان')
                        : Text(_roleName(player.role)),
              ),
            ),
          const SizedBox(height: 18),
          if (room.phase == GamePhase.lobby)
            FilledButton.icon(
              onPressed: () => _run(context, () => notifier.startGame(roomId, 'local-host')),
              icon: const Icon(Icons.play_arrow),
              label: const Text('شروع بازی (حداقل ۴ نفر)'),
            ),
          if (room.phase == GamePhase.night)
            FilledButton(
              onPressed: () => _run(context, () => notifier.beginDay(roomId)),
              child: const Text('پایان شب و شروع روز (آزمایشی)'),
            ),
          if (room.phase == GamePhase.dayDiscussion)
            FilledButton(
              onPressed: () => _run(context, () => notifier.beginVoting(roomId)),
              child: const Text('شروع رأی‌گیری'),
            ),
          if (room.phase == GamePhase.dayVoting)
            FilledButton(
              onPressed: () => _run(context, () => notifier.finishVoting(roomId, const {})),
              child: const Text('پایان رأی‌گیری بدون رأی (آزمایشی)'),
            ),
          if (room.phase == GamePhase.finished)
            const Text('بازی به پایان رسیده است.', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          const Text(
            'این لابی فعلاً محلی و آزمایشی است؛ بازیکنان اضافه‌شده ربات/نمونه هستند و به اینترنت متصل نیستند. نقش‌ها در نسخه آزمایشی روی همین دستگاه قابل مشاهده‌اند.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, height: 1.6),
          ),
        ],
      ),
    );
  }
}
