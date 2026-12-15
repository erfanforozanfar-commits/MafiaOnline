import '../domain/game_models.dart';

class GameEvent {
  const GameEvent({
    required this.roomId,
    required this.type,
    required this.payload,
    required this.sequence,
  });

  final String roomId;
  final String type;
  final Map<String, Object?> payload;
  final int sequence;
}

/// Implementations must authenticate and validate events on the server.
abstract interface class RealtimeGameTransport {
  Stream<GameEvent> watchRoom(String roomId);

  Future<void> sendEvent(GameEvent event);

  Future<void> disconnect();
}

abstract interface class VoiceRoomService {
  Future<void> connect({required String roomId, required String participantToken});

  Future<void> setMicrophoneEnabled(bool enabled);

  Future<void> disconnect();
}

/// The room snapshot is intentionally passed as a domain object, not trusted as
/// server truth. The server must issue the authoritative snapshot.
typedef RoomSnapshot = GameRoom;
