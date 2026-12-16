enum JokerRole {
  joker,
  mafiaBoss,
  natasha,
  nato,
  terrorist,
  detective,
  doctor,
  sniper,
  invulnerable,
  priest,
  freemason,
  gunner,
  cowboy,
  judge,
  commander,
  citizen,
}

enum ModeratorRank { first, second }

enum ModeratorAction {
  startMatch,
  kickPlayer,
  pauseMatch,
  resumeMatch,
  viewRoles,
  changePhase,
  manageMicrophones,
  endMatch,
  eliminatePlayer,
  revivePlayer,
}

class GameModeratorAssignment {
  const GameModeratorAssignment({
    required this.firstModeratorId,
    this.secondModeratorId,
  });

  final String firstModeratorId;
  final String? secondModeratorId;

  bool isModerator(String userId) => rankOf(userId) != null;

  bool canJoinAsPlayer(String userId) => !isModerator(userId);

  ModeratorRank? rankOf(String userId) {
    if (userId == firstModeratorId) return ModeratorRank.first;
    if (userId == secondModeratorId) return ModeratorRank.second;
    return null;
  }

  bool canPerform(String userId, ModeratorAction action) {
    final rank = rankOf(userId);
    if (rank == null) return false;
    if (rank == ModeratorRank.second &&
        (action == ModeratorAction.startMatch ||
         action == ModeratorAction.kickPlayer)) {
      return false;
    }
    return true;
  }

  static bool canAssign({
    required String actorId,
    required String roomCreatorId,
    bool isGroupManager = false,
    bool isGroupDeputy = false,
  }) =>
      actorId == roomCreatorId || isGroupManager || isGroupDeputy;
}

class JokerScenarioSettings {
  const JokerScenarioSettings({
    this.scenarioName = 'جوکر',
    this.enabledRoles = const {
      JokerRole.joker,
      JokerRole.mafiaBoss,
      JokerRole.natasha,
      JokerRole.nato,
      JokerRole.terrorist,
      JokerRole.detective,
      JokerRole.doctor,
      JokerRole.sniper,
      JokerRole.invulnerable,
      JokerRole.priest,
      JokerRole.freemason,
      JokerRole.gunner,
      JokerRole.cowboy,
      JokerRole.judge,
      JokerRole.commander,
      JokerRole.citizen,
    },
  });

  final String scenarioName;
  final Set<JokerRole> enabledRoles;
  bool get introNightAbilitiesEnabled => false;
}
