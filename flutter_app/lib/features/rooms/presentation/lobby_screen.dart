import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../game/domain/game_models.dart';
import '../data/room_controller.dart';

class LobbyScreen extends ConsumerWidget {
  const LobbyScreen({required this.roomId, super.key});

  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = ref.watch(roomControllerProvider);
    GameRoom? room;
    for (final item in rooms) {
      if (item.id == roomId) room = item;
    }
    if (room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('اتاق بازی')),
        body: const Center(child: Text('اتاق پیدا نشد.')),
      );
    }
    final currentRoom = room;
    return Scaffold(
      appBar: AppBar(title: Text(currentRoom.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(Icons.groups_rounded, size: 42, color: AppTheme.accent),
                  const SizedBox(height: 8),
                  Text('${currentRoom.players.length} بازیکن',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  const Text('لابی آزمایشی روی همین دستگاه'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('بازیکنان', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final player in currentRoom.players)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.surfaceAlt,
                  child: Icon(player.isHost ? Icons.star : Icons.person,
                      color: AppTheme.accent),
                ),
                title: Text(player.displayName),
                subtitle: Text(player.isHost ? 'میزبان' : 'بازیکن'),
                trailing: Text(
                  player.isReady ? 'آماده' : 'منتظر',
                  style: TextStyle(
                    color: player.isReady ? Colors.greenAccent : AppTheme.muted,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          const Text(
            'اتصال چندنفره و دعوت بازیکنان در مرحله اتصال سرور فعال می‌شود.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, height: 1.6),
          ),
        ],
      ),
    );
  }
}
