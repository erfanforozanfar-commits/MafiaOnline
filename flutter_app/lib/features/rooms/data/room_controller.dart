import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/domain/game_models.dart';
import '../../game/domain/mafia_game_engine.dart';

final roomControllerProvider =
    StateNotifierProvider<RoomController, List<GameRoom>>(
  (ref) => RoomController(),
);

class RoomController extends StateNotifier<List<GameRoom>> {
  RoomController() : super(const []);

  final MafiaGameEngine _engine = const MafiaGameEngine();

  GameRoom? roomById(String id) {
    for (final room in state) {
      if (room.id == id) return room;
    }
    return null;
  }

  GameRoom createRoom(String title, {int maxPlayers = 12, bool isPrivate = false}) {
    final room = _engine.createRoom(
      roomId: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      hostId: 'local-host',
      hostName: 'بازیکن',
      maxPlayers: maxPlayers,
      isPrivate: isPrivate,
    );
    state = [room, ...state];
    return room;
  }

  void _replace(GameRoom updated) {
    state = [
      for (final room in state) if (room.id == updated.id) updated else room,
    ];
  }

  void joinRoom(String roomId, String playerName) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    final id = 'guest-${DateTime.now().microsecondsSinceEpoch}';
    _replace(_engine.joinRoom(
      room: room,
      playerId: id,
      playerName: playerName,
    ));
  }

  void removePlayer(String roomId, String requesterId, String playerId) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    if (requesterId != room.hostId) throw const GameRuleException('فقط میزبان می‌تواند بازیکن را حذف کند.');
    if (playerId == room.hostId) throw const GameRuleException('میزبان را نمی‌توان حذف کرد.');
    if (room.phase != GamePhase.lobby) throw const GameRuleException('بعد از شروع بازی امکان حذف بازیکن نیست.');
    _replace(room.copyWith(players: room.players.where((p) => p.id != playerId).toList()));
  }

  void setReady(String roomId, String playerId, bool ready) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    _replace(_engine.setReady(room: room, playerId: playerId, ready: ready));
  }

  void startGame(String roomId, String requesterId) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    _replace(_engine.startGame(room: room, requesterId: requesterId));
  }

  void beginDay(String roomId) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    _replace(_engine.beginDayDiscussion(room));
  }

  void beginVoting(String roomId) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    _replace(_engine.beginVoting(room));
  }

  void finishVoting(String roomId, Map<String, String> votes) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    _replace(_engine.finishVoting(room: room, votesByPlayerId: votes));
  }
}
