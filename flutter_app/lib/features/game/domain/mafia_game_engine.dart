import 'dart:math';

import 'game_models.dart';

/// Pure game rules. A trusted server must own and validate production matches.
class MafiaGameEngine {
  const MafiaGameEngine();

  GameRoom createRoom({
    required String roomId,
    required String title,
    required String hostId,
    required String hostName,
    int maxPlayers = 12,
    bool isPrivate = false,
  }) {
    if (roomId.isEmpty || hostId.isEmpty || title.trim().isEmpty) {
      throw const GameRuleException('مشخصات اتاق کامل نیست.');
    }
    return GameRoom(
      id: roomId,
      title: title.trim(),
      maxPlayers: maxPlayers,
      isPrivate: isPrivate,
      hostId: hostId,
      players: [
        GamePlayer(id: hostId, displayName: hostName, isHost: true),
      ],
    );
  }

  GameRoom joinRoom({
    required GameRoom room,
    required String playerId,
    required String playerName,
  }) {
    if (room.phase != GamePhase.lobby) {
      throw const GameRuleException('بازی شروع شده است.');
    }
    if (room.players.any((player) => player.id == playerId)) {
      throw const GameRuleException('این بازیکن از قبل در اتاق است.');
    }
    if (room.players.length >= room.maxPlayers) {
      throw const GameRuleException('ظرفیت اتاق تکمیل است.');
    }
    if (playerId.isEmpty || playerName.trim().isEmpty) {
      throw const GameRuleException('اطلاعات بازیکن معتبر نیست.');
    }
    return room.copyWith(players: [
      ...room.players,
      GamePlayer(id: playerId, displayName: playerName.trim()),
    ]);
  }

  GameRoom setReady({
    required GameRoom room,
    required String playerId,
    required bool ready,
  }) {
    if (room.phase != GamePhase.lobby) {
      throw const GameRuleException('در این مرحله امکان تغییر آمادگی نیست.');
    }
    final index = room.players.indexWhere((player) => player.id == playerId);
    if (index < 0) throw const GameRuleException('بازیکن در اتاق نیست.');
    final players = [...room.players];
    players[index] = players[index].copyWith(isReady: ready);
    return room.copyWith(players: players);
  }

  GameRoom startGame({
    required GameRoom room,
    required String requesterId,
    Random? random,
  }) {
    if (requesterId != room.hostId) {
      throw const GameRuleException('فقط میزبان می‌تواند بازی را شروع کند.');
    }
    if (room.phase != GamePhase.lobby) {
      throw const GameRuleException('بازی قبلاً شروع شده است.');
    }
    if (room.players.length < 4) {
      throw const GameRuleException('برای شروع حداقل ۴ بازیکن لازم است.');
    }
    if (room.players.any((player) => !player.isReady && !player.isHost)) {
      throw const GameRuleException('همه بازیکنان باید آماده باشند.');
    }

    final roles = _rolesFor(room.players.length)..shuffle(random ?? Random());
    final players = <GamePlayer>[];
    for (var i = 0; i < room.players.length; i++) {
      players.add(room.players[i].copyWith(role: roles[i], isAlive: true));
    }
    return room.copyWith(
      players: players,
      phase: GamePhase.night,
      round: 1,
    );
  }

  List<MafiaRole> _rolesFor(int count) {
    final mafiaCount = max(1, count ~/ 4);
    final roles = <MafiaRole>[
      ...List.filled(mafiaCount, MafiaRole.mafia),
      MafiaRole.detective,
      MafiaRole.doctor,
    ];
    while (roles.length < count) {
      roles.add(MafiaRole.citizen);
    }
    return roles;
  }

  GameRoom beginDayDiscussion(GameRoom room) {
    if (room.phase != GamePhase.night) {
      throw const GameRuleException('اکنون زمان شب نیست.');
    }
    return room.copyWith(phase: GamePhase.dayDiscussion);
  }

  GameRoom beginVoting(GameRoom room) {
    if (room.phase != GamePhase.dayDiscussion) {
      throw const GameRuleException('ابتدا باید مرحله گفت‌وگو انجام شود.');
    }
    return room.copyWith(phase: GamePhase.dayVoting);
  }

  /// Map each voter ID to the ID they voted for.
  GameRoom finishVoting({
    required GameRoom room,
    required Map<String, String> votesByPlayerId,
  }) {
    if (room.phase != GamePhase.dayVoting) {
      throw const GameRuleException('اکنون زمان رأی‌گیری نیست.');
    }
    final aliveIds = room.players
        .where((player) => player.isAlive)
        .map((player) => player.id)
        .toSet();
    final counts = <String, int>{};

    for (final entry in votesByPlayerId.entries) {
      final voterId = entry.key;
      final targetId = entry.value;
      if (aliveIds.contains(voterId) &&
          aliveIds.contains(targetId) &&
          voterId != targetId) {
        counts.update(targetId, (value) => value + 1, ifAbsent: () => 1);
      }
    }

    String? eliminatedId;
    if (counts.isNotEmpty) {
      final highest = counts.values.reduce(max);
      final leaders = counts.entries
          .where((entry) => entry.value == highest)
          .map((entry) => entry.key)
          .toList();
      if (leaders.length == 1) eliminatedId = leaders.single;
    }

    final players = room.players.map((player) {
      if (player.id == eliminatedId) return player.copyWith(isAlive: false);
      return player;
    }).toList();

    final winner = _winner(players);
    return room.copyWith(
      players: players,
      phase: winner == null ? GamePhase.night : GamePhase.finished,
      round: room.round + (winner == null ? 1 : 0),
    );
  }

  String? _winner(List<GamePlayer> players) {
    final alive = players.where((player) => player.isAlive);
    final mafia = alive.where((player) => player.role == MafiaRole.mafia).length;
    final citizens = alive.length - mafia;
    if (mafia == 0) return 'شهروندان';
    if (mafia >= citizens) return 'مافیا';
    return null;
  }
}
