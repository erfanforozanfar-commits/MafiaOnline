enum ReferralCodeKind { player, group }

class ReferralCode {
  const ReferralCode({
    required this.value,
    required this.kind,
    required this.ownerId,
    required this.createdAt,
  });

  final String value;
  final ReferralCodeKind kind;
  final String ownerId;
  final DateTime createdAt;

  // Player referral codes are permanent. Group codes identify a group only;
  // they do not represent a player referral or a reward claim.
  bool get canBeRegenerated => false;
  bool get isPlayerReferral => kind == ReferralCodeKind.player;
  bool get isGroupIdentifier => kind == ReferralCodeKind.group;
}
