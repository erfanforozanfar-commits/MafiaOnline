import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class OnlineRoomSnapshot {
  const OnlineRoomSnapshot({required this.room, required this.players});
  final Map<String, dynamic> room;
  final List<Map<String, dynamic>> players;
}

class OnlineRoomMessage {
  const OnlineRoomMessage({required this.id, required this.userId, required this.name, required this.message, required this.createdAt});
  final int id;
  final String userId;
  final String name;
  final String message;
  final DateTime createdAt;

  factory OnlineRoomMessage.fromMap(Map<String, dynamic> map) => OnlineRoomMessage(
    id: map['id'] as int,
    userId: map['user_id'] as String,
    name: map['display_name'] as String,
    message: map['message'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
  );
}

/// Supabase-backed room operations. All writes that affect game state go
/// through database RPCs; the client never assigns or reads another player's role.
class OnlineRoomService {
  OnlineRoomService(this._client);
  final SupabaseClient _client;

  String get currentUserId {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw StateError('ابتدا وارد حساب کاربری شو.');
    return id;
  }

  Future<String> createRoom({
    required String title,
    required String displayName,
    required int maxPlayers,
    required bool isPrivate,
    required String scenario,
  }) async {
    final id = await _client.rpc('create_game_room', params: {
      'p_title': title,
      'p_display_name': displayName,
      'p_max_players': maxPlayers,
      'p_is_private': isPrivate,
      'p_scenario': scenario,
    });
    return id as String;
  }

  Future<String> joinByCode({required String code, required String displayName}) async {
    final id = await _client.rpc('join_game_room', params: {
      'p_invite_code': code,
      'p_display_name': displayName,
    });
    return id as String;
  }

  Future<void> setReady(String roomId, bool ready) async {
    await _client.rpc('set_game_room_ready', params: {'p_room_id': roomId, 'p_ready': ready});
  }

  Future<void> startGame(String roomId) async {
    await _client.rpc('start_game_room', params: {'p_room_id': roomId});
  }

  Future<void> advancePhase(String roomId, String phase) async {
    await _client.rpc('advance_game_phase', params: {'p_room_id': roomId, 'p_phase': phase});
  }

  Future<void> sendMessage(String roomId, String message) async {
    await _client.rpc('send_game_room_message', params: {'p_room_id': roomId, 'p_message': message});
  }

  Future<OnlineRoomSnapshot> loadRoom(String roomId) async {
    final room = await _client.from('game_rooms').select().eq('id', roomId).single();
    final players = await _client.from('game_room_players').select().eq('room_id', roomId).order('joined_at');
    return OnlineRoomSnapshot(
      room: Map<String, dynamic>.from(room),
      players: (players as List).map((e) => Map<String, dynamic>.from(e)).toList(),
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
          ..onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'game_rooms', filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'id', value: roomId), callback: (_) => refresh())
          ..onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'game_room_players', filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'room_id', value: roomId), callback: (_) => refresh())
          ..subscribe();
        await refresh();
      },
      onCancel: () async {
        closed = true;
        if (channel != null) await _client.removeChannel(channel!);
      },
    );
    return controller.stream;
  }

  Stream<List<OnlineRoomMessage>> watchMessages(String roomId) {
    late final StreamController<List<OnlineRoomMessage>> controller;
    RealtimeChannel? channel;
    var closed = false;
    Future<void> refresh() async {
      try {
        final rows = await _client.from('game_room_chat').select().eq('room_id', roomId).order('created_at');
        if (!closed) controller.add(rows.map((row) => OnlineRoomMessage.fromMap(Map<String, dynamic>.from(row))).toList());
      } catch (error, stack) {
        if (!closed) controller.addError(error, stack);
      }
    }
    controller = StreamController<List<OnlineRoomMessage>>(
      onListen: () async {
        channel = _client.channel('chat:$roomId')
          ..onPostgresChanges(event: PostgresChangeEvent.insert, schema: 'public', table: 'game_room_chat', filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'room_id', value: roomId), callback: (_) => refresh())
          ..subscribe();
        await refresh();
      },
      onCancel: () async {
        closed = true;
        if (channel != null) await _client.removeChannel(channel!);
      },
    );
    return controller.stream;
  }
}
