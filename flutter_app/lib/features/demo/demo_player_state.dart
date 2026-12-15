import 'package:flutter/foundation.dart';

class DemoGameRecord {
  const DemoGameRecord({
    required this.title,
    required this.date,
    required this.role,
    required this.result,
    required this.points,
  });

  final String title;
  final String date;
  final String role;
  final String result;
  final int points;
}

/// Shared in-memory state for the experimental build.
/// This is intentionally not persistent and is reset when the app restarts.
class DemoPlayerState extends ChangeNotifier {
  DemoPlayerState._();

  static final DemoPlayerState instance = DemoPlayerState._();

  String displayName = 'بازیکن آزمایشی';
  String username = 'mafia_player';
  String bio = 'آماده برای یک بازی هیجان‌انگیز';

  int coins = 500;
  String referralCode = 'MAFIA-7K2P9';
  String selectedFrame = 'قاب کلاسیک';
  String selectedBadge = 'تازه‌وارد';

  final Set<String> ownedItems = <String>{'frame_classic', 'badge_newcomer'};

  final List<DemoGameRecord> gameHistory = <DemoGameRecord>[
    const DemoGameRecord(
      title: 'اتاق آزمایشی شماره ۱۲',
      date: '۱۴۰۵/۰۹/۲۴',
      role: 'شهروند',
      result: 'پیروزی شهروندان',
      points: 120,
    ),
    const DemoGameRecord(
      title: 'اتاق آزمایشی شماره ۰۸',
      date: '۱۴۰۵/۰۹/۲۲',
      role: 'کارآگاه',
      result: 'پیروزی شهروندان',
      points: 180,
    ),
    const DemoGameRecord(
      title: 'اتاق آزمایشی شماره ۰۵',
      date: '۱۴۰۵/۰۹/۲۰',
      role: 'مافیا',
      result: 'شکست مافیا',
      points: 40,
    ),
  ];

  int get totalGames => gameHistory.length;
  int get totalWins => gameHistory.where((game) => game.result.startsWith('پیروزی')).length;
  int get totalPoints => gameHistory.fold<int>(0, (sum, game) => sum + game.points);

  void updateProfile({
    required String name,
    required String user,
    required String about,
  }) {
    displayName = name;
    username = user;
    bio = about;
    notifyListeners();
  }

  bool purchase({
    required String itemId,
    required int price,
  }) {
    if (ownedItems.contains(itemId)) return false;
    if (coins < price) return false;
    coins -= price;
    ownedItems.add(itemId);
    notifyListeners();
    return true;
  }

  bool equipFrame(String itemId, String label) {
    if (!ownedItems.contains(itemId)) return false;
    selectedFrame = label;
    notifyListeners();
    return true;
  }

  bool equipBadge(String itemId, String label) {
    if (!ownedItems.contains(itemId)) return false;
    selectedBadge = label;
    notifyListeners();
    return true;
  }
}
