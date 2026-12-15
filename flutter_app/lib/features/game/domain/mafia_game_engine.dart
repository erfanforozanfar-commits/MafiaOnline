import 'dart:math';
import 'game_models.dart';

/// Local preview rules only. A trusted backend must own production matches.
class MafiaGameEngine {
  const MafiaGameEngine();

  GameRoom createRoom({required String roomId, required String title, required String hostId, required String hostName, required String code, int maxPlayers = 12, bool isPrivate = false, String scenario = 'کلاسیک'}) {
    if (roomId.isEmpty || hostId.isEmpty || title.trim().isEmpty || code.isEmpty) throw const GameRuleException('مشخصات اتاق کامل نیست.');
    if (maxPlayers < 4 || maxPlayers > 16) throw const GameRuleException('ظرفیت اتاق باید بین ۴ تا ۱۶ نفر باشد.');
    return GameRoom(id: roomId, title: title.trim(), hostId: hostId, code: code, maxPlayers: maxPlayers, isPrivate: isPrivate, scenario: scenario, players: [GamePlayer(id: hostId, displayName: hostName, isHost: true)]);
  }

  GameRoom joinRoom({required GameRoom room, required String playerId, required String playerName}) {
    if (room.phase != GamePhase.lobby) throw const GameRuleException('بازی شروع شده است.');
    if (room.players.any((p) => p.id == playerId)) throw const GameRuleException('این بازیکن از قبل در اتاق است.');
    if (room.players.length >= room.maxPlayers) throw const GameRuleException('ظرفیت اتاق تکمیل است.');
    if (playerId.isEmpty || playerName.trim().isEmpty) throw const GameRuleException('اطلاعات بازیکن معتبر نیست.');
    return room.copyWith(players: [...room.players, GamePlayer(id: playerId, displayName: playerName.trim())]);
  }

  GameRoom setReady({required GameRoom room, required String playerId, required bool ready}) {
    if (room.phase != GamePhase.lobby) throw const GameRuleException('در این مرحله امکان تغییر آمادگی نیست.');
    final i = room.players.indexWhere((p) => p.id == playerId);
    if (i < 0) throw const GameRuleException('بازیکن در اتاق نیست.');
    final players = [...room.players];
    players[i] = players[i].copyWith(isReady: ready);
    return room.copyWith(players: players);
  }

  GameRoom removePlayer({required GameRoom room, required String requesterId, required String playerId}) {
    if (room.phase != GamePhase.lobby) throw const GameRuleException('پس از شروع بازی امکان حذف بازیکن نیست.');
    if (requesterId != room.hostId) throw const GameRuleException('فقط میزبان می‌تواند بازیکن را حذف کند.');
    if (playerId == room.hostId) throw const GameRuleException('میزبان نمی‌تواند خودش را حذف کند.');
    if (!room.players.any((p) => p.id == playerId)) throw const GameRuleException('بازیکن پیدا نشد.');
    return room.copyWith(players: room.players.where((p) => p.id != playerId).toList());
  }

  GameRoom startGame({required GameRoom room, required String requesterId, Random? random}) {
    if (requesterId != room.hostId) throw const GameRuleException('فقط میزبان می‌تواند بازی را شروع کند.');
    if (room.phase != GamePhase.lobby) throw const GameRuleException('بازی قبلاً شروع شده است.');
    if (room.players.length < 4) throw const GameRuleException('برای شروع حداقل ۴ بازیکن لازم است.');
    if (room.players.any((p) => !p.isReady && !p.isHost)) throw const GameRuleException('همه بازیکنان باید آماده باشند.');
    final roles = _rolesFor(room.players.length)..shuffle(random ?? Random());
    final players = [for (var i = 0; i < room.players.length; i++) room.players[i].copyWith(role: roles[i], isAlive: true)];
    return room.copyWith(players: players, phase: GamePhase.night, round: 1);
  }

  List<MafiaRole> _rolesFor(int count) {
    final mafiaCount = max(1, count ~/ 4);
    final roles = <MafiaRole>[...List.filled(mafiaCount, MafiaRole.mafia), MafiaRole.detective, MafiaRole.doctor];
    while (roles.length < count) { roles.add(MafiaRole.citizen); }
    return roles;
  }

  GameRoom beginDayDiscussion(GameRoom room) {
    if (room.phase != GamePhase.night) throw const GameRuleException('اکنون زمان شب نیست.');
    return room.copyWith(phase: GamePhase.dayDiscussion);
  }
  GameRoom beginVoting(GameRoom room) {
    if (room.phase != GamePhase.dayDiscussion) throw const GameRuleException('ابتدا باید مرحله گفت‌وگو انجام شود.');
    return room.copyWith(phase: GamePhase.dayVoting);
  }
  GameRoom finishVoting({required GameRoom room, required Map<String, String> votesByPlayerId}) {
    if (room.phase != GamePhase.dayVoting) throw const GameRuleException('اکنون زمان رأی‌گیری نیست.');
    final alive = room.players.where((p) => p.isAlive).map((p) => p.id).toSet();
    final counts = <String, int>{};
    for (final vote in votesByPlayerId.entries) {
      if (alive.contains(vote.key) && alive.contains(vote.value) && vote.key != vote.value) counts.update(vote.value, (v) => v + 1, ifAbsent: () => 1);
    }
    String? eliminated;
    if (counts.isNotEmpty) {
      final highest = counts.values.reduce(max);
      final leaders = counts.entries.where((e) => e.value == highest).map((e) => e.key).toList();
      if (leaders.length == 1) eliminated = leaders.single;
    }
    final players = room.players.map((p) => p.id == eliminated ? p.copyWith(isAlive: false) : p).toList();
    final winner = _winner(players);
    return room.copyWith(players: players, phase: winner == null ? GamePhase.night : GamePhase.finished, round: room.round + (winner == null ? 1 : 0));
  }
  String? _winner(List<GamePlayer> players) {
    final alive = players.where((p) => p.isAlive);
    final mafia = alive.where((p) => p.role == MafiaRole.mafia).length;
    final citizens = alive.length - mafia;
    if (mafia == 0) return 'شهروندان';
    if (mafia >= citizens) return 'مافیا';
    return null;
  }
}
