enum MafiaRole { citizen, mafia, detective, doctor }
enum GamePhase { lobby, night, dayDiscussion, dayVoting, finished }

class GamePlayer {
  const GamePlayer({required this.id, required this.displayName, this.isHost = false, this.isReady = false, this.isAlive = true, this.role});
  final String id;
  final String displayName;
  final bool isHost;
  final bool isReady;
  final bool isAlive;
  final MafiaRole? role;
  GamePlayer copyWith({bool? isReady, bool? isAlive, MafiaRole? role}) => GamePlayer(
    id: id, displayName: displayName, isHost: isHost,
    isReady: isReady ?? this.isReady, isAlive: isAlive ?? this.isAlive, role: role ?? this.role,
  );
}

class GameRoom {
  const GameRoom({
    required this.id, required this.title, required this.hostId, required this.players,
    this.phase = GamePhase.lobby, this.round = 0, this.maxPlayers = 12,
    this.isPrivate = false, this.code = '', this.scenario = 'کلاسیک',
  });
  final String id;
  final String title;
  final String hostId;
  final List<GamePlayer> players;
  final GamePhase phase;
  final int round;
  final int maxPlayers;
  final bool isPrivate;
  final String code;
  final String scenario;
  GameRoom copyWith({List<GamePlayer>? players, GamePhase? phase, int? round, int? maxPlayers, bool? isPrivate, String? scenario}) => GameRoom(
    id: id, title: title, hostId: hostId, players: players ?? this.players,
    phase: phase ?? this.phase, round: round ?? this.round,
    maxPlayers: maxPlayers ?? this.maxPlayers, isPrivate: isPrivate ?? this.isPrivate,
    code: code, scenario: scenario ?? this.scenario,
  );
}

class GameRuleException implements Exception {
  const GameRuleException(this.message);
  final String message;
  @override
  String toString() => message;
}
