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

  GameRoom createRoom(String title) {
    final room = _engine.createRoom(
      roomId: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      hostId: 'local-host',
      hostName: 'بازیکن',
    );
    state = [room, ...state];
    return room;
  }
}
