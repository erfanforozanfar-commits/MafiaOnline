import 'package:flutter_test/flutter_test.dart';
import 'package:mafia_online/features/game/domain/mafia_game_engine.dart';
import 'package:mafia_online/features/game/domain/game_models.dart';

void main() {
  const engine = MafiaGameEngine();

  test('room starts only after minimum players are ready', () {
    var room = engine.createRoom(
      roomId: 'room-1',
      title: 'اتاق آزمایشی',
      hostId: 'host',
      hostName: 'میزبان',
    );
    for (var i = 1; i <= 3; i++) {
      room = engine.joinRoom(
        room: room,
        playerId: 'p$i',
        playerName: 'بازیکن $i',
      );
      room = engine.setReady(room: room, playerId: 'p$i', ready: true);
    }

    final started = engine.startGame(room: room, requesterId: 'host');
    expect(started.phase, GamePhase.night);
    expect(started.round, 1);
    expect(started.players.every((player) => player.role != null), isTrue);
  });

  test('non-host cannot start a game', () {
    var room = engine.createRoom(
      roomId: 'room-2',
      title: 'اتاق',
      hostId: 'host',
      hostName: 'میزبان',
    );
    for (var i = 1; i <= 3; i++) {
      room = engine.joinRoom(room: room, playerId: 'p$i', playerName: 'P$i');
      room = engine.setReady(room: room, playerId: 'p$i', ready: true);
    }
    expect(
      () => engine.startGame(room: room, requesterId: 'p1'),
      throwsA(isA<GameRuleException>()),
    );
  });

  test('duplicate player cannot join twice', () {
    final room = engine.createRoom(
      roomId: 'room-3',
      title: 'اتاق',
      hostId: 'host',
      hostName: 'میزبان',
    );
    expect(
      () => engine.joinRoom(room: room, playerId: 'host', playerName: 'میزبان'),
      throwsA(isA<GameRuleException>()),
    );
  });
}
