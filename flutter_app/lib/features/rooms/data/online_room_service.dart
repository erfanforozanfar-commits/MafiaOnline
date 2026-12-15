import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

class OnlineRoomSnapshot {
  const OnlineRoomSnapshot({required this.room, required this.players});

  final Map<String, dynamic> room;
  final List<Map<String, dynamic>> players;
}

/// Online room operations backed by the project's actual Supabase schema:
/// game_rooms, room_members, and profiles.
class OnlineRoomService {
  OnlineRoomService(this._client);

  final SupabaseClient _client;

  String get currentUserId {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw StateError('ابتدا وارد حساب کاربری شو.');
    }
    return id;
  }

  Future<Map<String, dynamic>> createRoom({
    required String roomName,
    required int maxPlayers,
    required bool isPrivate,
  }) async {
    final result = await _client.rpc(
      'create_room',
      params: {
        'p_room_name': roomName.trim(),
        'p_max_players': maxPlayers,
        'p_visibility': isPrivate ? 'private' : 'public',
      },
    );
    return Map<String, dynamic>.from(result as Map);
  }

  Future<String> joinByCode(String code) async {
    final result = await _client.rpc(
      'join_room',
      params: {'p_room_code': code.trim().toUpperCase()},
    );
    final data = Map<String, dynamic>.from(result as Map);
    final roomId = data['room_id'];
    if (roomId == null) {
      throw StateError('سرور شناسه اتاق را برنگرداند.');
    }
    return roomId.toString();
  }

  Future<void> setReady(String roomId, bool ready) async {
    await _client
        .from('room_members')
        .update({'is_ready': ready})
        .eq('room_id', roomId)
        .eq('user_id', currentUserId);
  }

  Future<String> startMatch(String roomId) async {
    final result = await _client.rpc(
      'start_match',
      params: {'p_room_id': roomId},
    );
    if (result == null) {
      throw StateError('سرور شناسه مسابقه را برنگرداند.');
    }
    return result.toString();
  }

  Future<List<Map<String, dynamic>>> loadPublicRooms() async {
    final rows = await _client
        .from('game_rooms')
        .select()
        .eq('visibility', 'public')
        .eq('status', 'waiting')
        .order('created_at', ascending: false);
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<OnlineRoomSnapshot> loadRoom(String roomId) async {
    final room = await _client
        .from('game_rooms')
        .select()
        .eq('id', roomId)
        .single();

    final memberRows = await _client
        .from('room_members')
        .select('user_id, joined_at, is_ready')
        .eq('room_id', roomId)
        .order('joined_at');

    final members = memberRows
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
    final userIds = members
        .map((member) => member['user_id'].toString())
        .toSet()
        .toList();

    final profilesById = <String, Map<String, dynamic>>{};
    if (userIds.isNotEmpty) {
      final profiles = await _client
          .from('profiles')
          .select('id, username, avatar_url')
          .inFilter('id', userIds);
      for (final profile in profiles) {
        final item = Map<String, dynamic>.from(profile);
        profilesById[item['id'].toString()] = item;
      }
    }

    final hostId = room['created_by'].toString();
    final players = members.map((member) {
      final userId = member['user_id'].toString();
      final profile = profilesById[userId] ?? const <String, dynamic>{};
      return <String, dynamic>{
        ...member,
        'username': profile['username'] ?? 'بازیکن',
        'avatar_url': profile['avatar_url'],
        'is_host': userId == hostId,
      };
    }).toList();

    return OnlineRoomSnapshot(
      room: Map<String, dynamic>.from(room),
      players: players,
    );
  }

  Stream<OnlineRoomSnapshot> watchRoom(String roomId) {
    late final StreamController<OnlineRoomSnapshot> controller;
    RealtimeChannel? channel;
    var closed = false;

    Future<void> refresh() async {
      try {
        final snapshot = await loadRoom(roomId);
        if (!closed) controller.add(snapshot);
      } catch (error, stack) {
        if (!closed) controller.addError(error, stack);
      }
    }

    controller = StreamController<OnlineRoomSnapshot>(
      onListen: () async {
        channel = _client.channel('room:$roomId')
          ..onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'game_rooms',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: roomId,
            ),
            callback: (_) => refresh(),
          )
          ..onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'room_members',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'room_id',
              value: roomId,
            ),
            callback: (_) => refresh(),
          )
          ..subscribe();
        await refresh();
      },
      onCancel: () async {
        closed = true;
        if (channel != null) {
          await _client.removeChannel(channel!);
        }
      },
    );
    return controller.stream;
  }
}
