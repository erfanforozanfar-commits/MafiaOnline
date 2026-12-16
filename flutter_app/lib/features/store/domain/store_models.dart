enum StoreShelf { popular, newArrivals, rare, epic, legendary }
enum ItemRarity { rare, epic, legendary }
enum OwnedItemKind { avatar, frame, badge, theme }
enum GiftStatus { pending, accepted, rejected, expired }
enum WalletTransactionType { purchase, reward, giftSent, giftRefund, payment, refund }
enum WalletTransactionStatus { pending, successful, failed, refunded }

class StoreItem {
  const StoreItem({
    required this.id,
    required this.name,
    required this.description,
    required this.rarity,
    required this.kind,
    required this.shelves,
    required this.iconCode,
    this.isGiftable = true,
  });

  final String id;
  final String name;
  final String description;
  final ItemRarity rarity;
  final OwnedItemKind kind;
  final Set<StoreShelf> shelves;
  final int iconCode;
  final bool isGiftable;

  int get price => switch (rarity) {
    ItemRarity.rare => 5500,
    ItemRarity.epic => 10800,
    ItemRarity.legendary => 289000,
  };

  bool get isPermanent => true;
  bool get canResell => false;
  bool get canTransferAfterPurchase => false;
}

class PendingGift {
  const PendingGift({
    required this.id,
    required this.itemId,
    required this.senderId,
    required this.receiverId,
    required this.sentAt,
    this.status = GiftStatus.pending,
  });

  final String id;
  final String itemId;
  final String senderId;
  final String receiverId;
  final DateTime sentAt;
  final GiftStatus status;

  DateTime get responseDeadline => sentAt.add(const Duration(days: 7));
  bool canRespondAt(DateTime now) =>
      status == GiftStatus.pending && now.isBefore(responseDeadline);
}

class RandomRewardClaim {
  const RandomRewardClaim({
    required this.userId,
    required this.claimedAt,
    required this.rewardType,
    required this.rewardDescription,
  });

  final String userId;
  final DateTime claimedAt;
  final String rewardType;
  final String rewardDescription;
}

class RandomRewardPolicy {
  const RandomRewardPolicy({this.maxWinnerBoxesPerDay = 3});
  final int maxWinnerBoxesPerDay;

  int remainingBoxes(int alreadyClaimed) =>
      (maxWinnerBoxesPerDay - alreadyClaimed).clamp(0, maxWinnerBoxesPerDay);

  bool canClaim(int alreadyClaimed) =>
      alreadyClaimed < maxWinnerBoxesPerDay;
}

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.type,
    required this.status,
    required this.amount,
    required this.description,
    required this.createdAt,
    this.referenceId,
  });

  final String id;
  final WalletTransactionType type;
  final WalletTransactionStatus status;
  final int amount;
  final String description;
  final DateTime createdAt;
  final String? referenceId;
}
