import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

class OnlineMatchSnapshot {
  const OnlineMatchSnapshot({
    required this.match,
    required this.players,
  });

  final Map<String, dynamic> match;
  final List<Map<String, dynamic>> players;
}

class OnlineMatchService {
  OnlineMatchService(this._client);

  final SupabaseClient _client;

  Future<OnlineMatchSnapshot> loadMatch(String matchId) async {
    final match = await _client
        .from('matches')
        .select('id, room_id, status, started_at, ended_at')
        .eq('id', matchId)
        .single();

    final rows = await _client
        .from('match_players')
        .select('match_id, user_id')
        .eq('match_id', matchId);

    final players = rows
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
    final userIds = players
        .map((player) => player['user_id'].toString())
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

    final enrichedPlayers = players.map((player) {
      final userId = player['user_id'].toString();
      final profile = profilesById[userId] ?? const <String, dynamic>{};
      return <String, dynamic>{
        'user_id': userId,
        'username': profile['username'] ?? 'بازیکن',
        'avatar_url': profile['avatar_url'],
      };
    }).toList();

    return OnlineMatchSnapshot(
      match: Map<String, dynamic>.from(match),
      players: enrichedPlayers,
    );
  }

  Stream<OnlineMatchSnapshot> watchMatch(String matchId) {
    late final StreamController<OnlineMatchSnapshot> controller;
    RealtimeChannel? channel;
    var closed = false;

    Future<void> refresh() async {
      try {
        final snapshot = await loadMatch(matchId);
        if (!closed) controller.add(snapshot);
      } catch (error, stack) {
        if (!closed) controller.addError(error, stack);
      }
    }

    controller = StreamController<OnlineMatchSnapshot>(
      onListen: () async {
        channel = _client.channel('match:$matchId')
          ..onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'matches',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: matchId,
            ),
            callback: (_) => refresh(),
          )
          ..onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'match_players',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'match_id',
              value: matchId,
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
