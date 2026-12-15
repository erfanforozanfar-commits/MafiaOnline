import 'package:flutter_test/flutter_test.dart';
import 'package:mafia_online/features/game/domain/game_models.dart';
import 'package:mafia_online/features/game/domain/mafia_game_engine.dart';

void main() {
  const engine = MafiaGameEngine();

  GameRoom votingRoom() => GameRoom(
        id: 'r1',
        title: 'آزمایش',
        hostId: 'p1',
        phase: GamePhase.dayVoting,
        round: 1,
        players: const [
          GamePlayer(id: 'p1', displayName: 'یک', role: MafiaRole.mafia),
          GamePlayer(id: 'p2', displayName: 'دو', role: MafiaRole.citizen),
          GamePlayer(id: 'p3', displayName: 'سه', role: MafiaRole.detective),
          GamePlayer(id: 'p4', displayName: 'چهار', role: MafiaRole.doctor),
        ],
      );

  test('room starts only after minimum players are ready', () {
    var room = engine.createRoom(
      roomId: 'room-1',
      title: 'اتاق آزمایشی',
      hostId: 'host',
      hostName: 'میزبان',
      code: '123456',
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
      code: '123456',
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
      code: '123456',
    );
    expect(
      () => engine.joinRoom(room: room, playerId: 'host', playerName: 'میزبان'),
      throwsA(isA<GameRuleException>()),
    );
  });

  test('voting eliminates the unique highest-voted player', () {
    final result = engine.finishVoting(
      room: votingRoom(),
      votesByPlayerId: const {
        'p2': 'p1',
        'p3': 'p1',
        'p4': 'p1',
        'p1': 'p2',
      },
    );

    expect(result.players.first.role, MafiaRole.mafia);
    expect(result.players.first.isAlive, isFalse);
    expect(result.phase, GamePhase.finished);
  });

  test('a tied vote does not eliminate anyone', () {
    final result = engine.finishVoting(
      room: votingRoom(),
      votesByPlayerId: const {
        'p1': 'p2',
        'p2': 'p3',
        'p3': 'p2',
        'p4': 'p3',
      },
    );

    expect(result.players.every((player) => player.isAlive), isTrue);
    expect(result.phase, GamePhase.night);
    expect(result.round, 2);
  });

  test('dead or unknown voters cannot affect the result', () {
    final room = votingRoom().copyWith(
      players: [
        ...votingRoom().players,
        const GamePlayer(
          id: 'dead',
          displayName: 'حذف‌شده',
          isAlive: false,
          role: MafiaRole.citizen,
        ),
      ],
    );
    final result = engine.finishVoting(
      room: room,
      votesByPlayerId: const {
        'dead': 'p1',
        'not-in-room': 'p1',
        'p2': 'p3',
        'p3': 'p2',
        'p4': 'p2',
      },
    );

    expect(result.players.firstWhere((p) => p.id == 'p1').isAlive, isTrue);
  });
}
