import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../game/domain/game_models.dart';
import '../../game/domain/mafia_game_engine.dart';

final roomControllerProvider = StateNotifierProvider<RoomController, List<GameRoom>>((ref) => RoomController());

class RoomController extends StateNotifier<List<GameRoom>> {
  RoomController() : super(const []);
  final MafiaGameEngine _engine = const MafiaGameEngine();
  final Random _random = Random();

  GameRoom? roomById(String id) {
    for (final room in state) { if (room.id == id) return room; }
    return null;
  }

  String _newCode() {
    String code;
    do { code = (100000 + _random.nextInt(900000)).toString(); }
    while (state.any((room) => room.code == code));
    return code;
  }

  GameRoom createRoom(String title, {int maxPlayers = 12, bool isPrivate = false, String scenario = 'کلاسیک'}) {
    final room = _engine.createRoom(
      roomId: DateTime.now().microsecondsSinceEpoch.toString(), title: title,
      hostId: 'local-host', hostName: 'میزبان', code: _newCode(),
      maxPlayers: maxPlayers, isPrivate: isPrivate, scenario: scenario,
    );
    state = [room, ...state];
    return room;
  }

  GameRoom? roomByCode(String code) {
    for (final room in state) {
      if (room.code == code.trim() && !room.isPrivate && room.phase == GamePhase.lobby) return room;
    }
    return null;
  }

  void _replace(GameRoom updated) { state = [for (final room in state) if (room.id == updated.id) updated else room]; }

  void joinRoom(String roomId, String playerName) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    _replace(_engine.joinRoom(room: room, playerId: 'guest-' + DateTime.now().microsecondsSinceEpoch.toString(), playerName: playerName));
  }

  GameRoom joinByCode(String code, String playerName) {
    final room = roomByCode(code);
    if (room == null) throw const GameRuleException('اتاق عمومی فعالی با این کد پیدا نشد.');
    final updated = _engine.joinRoom(room: room, playerId: 'guest-' + DateTime.now().microsecondsSinceEpoch.toString(), playerName: playerName);
    _replace(updated);
    return updated;
  }

  void setReady(String roomId, String playerId, bool ready) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    _replace(_engine.setReady(room: room, playerId: playerId, ready: ready));
  }

  void removePlayer(String roomId, String requesterId, String playerId) {
    final room = roomById(roomId);
    if (room == null) throw const GameRuleException('اتاق پیدا نشد.');
    _replace(_engine.removePlayer(room: room, requesterId: requesterId, playerId: playerId));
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
