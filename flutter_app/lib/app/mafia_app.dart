import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_mode_provider.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/rooms/presentation/rooms_screen.dart';
import '../features/groups/presentation/groups_screen.dart';
import '../features/referrals/presentation/referral_screen.dart';
import '../features/game/presentation/game_control_screen.dart';
import '../features/rooms/presentation/lobby_screen.dart';
import '../features/social/presentation/social_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/game/presentation/extended_game_screens.dart';
import '../features/store/presentation/mafia_store_screen.dart';
import '../features/wallet/presentation/mafia_wallet_screen.dart';
import '../features/random_game/presentation/random_game_screen.dart';
import '../features/store/presentation/gifts_inventory_screen.dart';

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
    GoRoute(path: '/rooms', builder: (context, state) => const RoomsScreen()),
    GoRoute(path: '/groups', builder: (context, state) => const GroupsScreen()),
    GoRoute(path: '/referrals', builder: (context, state) => const ReferralScreen()),
    GoRoute(path: '/game-settings', builder: (context, state) => const GameControlScreen()),
    GoRoute(
      path: '/rooms/:roomId',
      builder: (context, state) =>
          LobbyScreen(roomId: state.pathParameters['roomId']!),
    ),
    GoRoute(path: '/social', builder: (context, state) => const SocialScreen()),
    GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
    GoRoute(path: '/store', builder: (context, state) => const MafiaStoreScreen()),
    GoRoute(path: '/wallet', builder: (context, state) => const MafiaWalletScreen()),
    GoRoute(path: '/messages', builder: (context, state) => const MessagesScreen()),
    GoRoute(path: '/roles', builder: (context, state) => const RoleSelectionScreen()),
    GoRoute(path: '/random-game', builder: (context, state) => const RandomGameScreen()),
    GoRoute(path: '/random-game/session/:sessionId', builder: (context, state) => RandomMatchSessionScreen(sessionId: state.pathParameters['sessionId']!)),
    GoRoute(path: '/gifts', builder: (context, state) => const MafiaGiftsScreen()),
    GoRoute(path: '/inventory', builder: (context, state) => const MafiaInventoryScreen()),
    GoRoute(
      path: '/match',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return MatchScreen(
          matchId: extra?['matchId']?.toString(),
          roomId: extra?['roomId']?.toString(),
        );
      },
    ),
  ],
);

class MafiaOnlineApp extends ConsumerWidget {
  const MafiaOnlineApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'مافیا آنلاین',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: _router,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
