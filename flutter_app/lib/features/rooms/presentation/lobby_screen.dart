import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../game/domain/game_models.dart';
import '../../game/presentation/game_visuals.dart';
import '../data/room_controller.dart';

class LobbyScreen extends ConsumerWidget {
  const LobbyScreen({required this.roomId, super.key});
  final String roomId;

  Future<void> _addDemoPlayer(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('افزودن بازیکن آزمایشی'),
        content: TextField(controller: controller, maxLength: 20, decoration: const InputDecoration(labelText: 'نام بازیکن')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('لغو')),
          FilledButton(onPressed: () { if (controller.text.trim().isNotEmpty) Navigator.pop(dialogContext, controller.text.trim()); }, child: const Text('افزودن')),
        ],
      ),
    );
    controller.dispose();
    if (name == null) return;
    try {
      ref.read(roomControllerProvider.notifier).joinRoom(roomId, name);
    } on GameRuleException catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  void _run(BuildContext context, VoidCallback action) {
    try {
      action();
    } on GameRuleException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  String _phaseName(GamePhase phase) => switch (phase) {
    GamePhase.lobby => 'لابی انتظار',
    GamePhase.night => 'شب',
    GamePhase.dayDiscussion => 'گفت‌وگوی روز',
    GamePhase.dayVoting => 'رأی‌گیری',
    GamePhase.finished => 'پایان بازی',
  };


  Widget _playerSeat(GamePlayer player, GamePhase phase) {
    final active = player.isReady || phase != GamePhase.lobby;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: player.isHost ? AppTheme.accent.withValues(alpha: .65) : const Color(0xFF353844)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(alignment: Alignment.bottomRight, children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.surfaceAlt, border: Border.all(color: player.isHost ? AppTheme.accent : const Color(0xFF555966), width: 1.5)),
            child: Icon(player.isHost ? Icons.workspace_premium_rounded : Icons.person_rounded, color: AppTheme.accent, size: 29),
          ),
          Container(width: 13, height: 13, decoration: BoxDecoration(shape: BoxShape.circle, color: active ? const Color(0xFF62C68A) : const Color(0xFF777B86), border: Border.all(color: AppTheme.surface, width: 2))),
        ]),
        const SizedBox(height: 7),
        Text(player.displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(player.isHost ? 'میزبان' : phase == GamePhase.lobby ? (player.isReady ? 'آماده' : 'در انتظار') : (player.isAlive ? 'در بازی' : 'حذف‌شده'),
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 9, color: player.isReady || player.isHost ? AppTheme.accent : AppTheme.muted)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = ref.watch(roomControllerProvider).where((r) => r.id == roomId).firstOrNull;
    if (room == null) return Scaffold(appBar: AppBar(title: const Text('اتاق بازی')), body: const Center(child: Text('اتاق پیدا نشد.')));
    final notifier = ref.read(roomControllerProvider.notifier);
    final isLobby = room.phase == GamePhase.lobby;
    final isHost = room.hostId == 'local-host';
    return Scaffold(
      floatingActionButton: isLobby ? FloatingActionButton.extended(
        onPressed: () => _addDemoPlayer(context, ref),
        backgroundColor: AppTheme.accent,
        foregroundColor: const Color(0xFF211A12),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('افزودن بازیکن'),
      ) : null,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 100),
              sliver: SliverList(delegate: SliverChildListDelegate([
                Row(children: [
                  IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_forward_rounded)),
                  const Expanded(child: Text('میز بازی', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900))),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12)), child: Row(children: [Icon(room.isPrivate ? Icons.lock_outline : Icons.public, size: 13, color: AppTheme.accent), const SizedBox(width: 5), Text(room.isPrivate ? 'خصوصی' : 'عمومی', style: const TextStyle(fontSize: 10))])),
                ]),
                const SizedBox(height: 12),
                MafiaSceneBanner(
                  isNight: room.phase == GamePhase.night,
                  title: room.phase == GamePhase.night ? 'شب مافیا' : 'شهر مافیا',
                  subtitle: room.phase == GamePhase.night ? 'شهر در سکوت فرو رفته است' : 'بازیکنان برای شروع بازی آماده می‌شوند',
                  height: 150,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(23), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF49382A), Color(0xFF25212A), Color(0xFF191B23)]), border: Border.all(color: AppTheme.accent.withValues(alpha: .42))),
                  child: Column(children: [
                    const Icon(Icons.theater_comedy_rounded, size: 38, color: AppTheme.accent),
                    const SizedBox(height: 8),
                    Text(room.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text('${room.scenario} • ${_phaseName(room.phase)}', style: const TextStyle(color: Color(0xFFD8C9B0), fontSize: 11)),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: _infoPill(Icons.groups_rounded, '${room.players.length}/${room.maxPlayers} نفر')),
                      const SizedBox(width: 8),
                      Expanded(child: _infoPill(Icons.flag_outlined, room.round == 0 ? 'شروع نشده' : 'دور ${room.round}')),
                      const SizedBox(width: 8),
                      Expanded(child: _infoPill(Icons.shield_outlined, room.scenario)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 12),
                Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9), decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF30333E))), child: Row(children: [
                  const Icon(Icons.vpn_key_rounded, color: AppTheme.accent, size: 18), const SizedBox(width: 9),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('کد دعوت اتاق', style: TextStyle(color: AppTheme.muted, fontSize: 10)), Text(room.code, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 16))])),
                  IconButton(tooltip: 'کپی کد', onPressed: () { Clipboard.setData(ClipboardData(text: room.code)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('کد دعوت کپی شد.'))); }, icon: const Icon(Icons.copy_rounded)),
                ])),
                const SizedBox(height: 20),
                Row(children: [const Expanded(child: Text('صندلی‌های بازیکنان', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900))), Text('${room.players.length} نفر', style: const TextStyle(color: AppTheme.muted, fontSize: 11))]),
                const SizedBox(height: 11),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFF171A22), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF30333E))),
                  child: Column(children: [
                    Container(height: 44, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFF29362F), borderRadius: BorderRadius.circular(40), border: Border.all(color: const Color(0xFF54745F).withValues(alpha: .6))), child: const Text('میز گفت‌وگوی شهر', style: TextStyle(color: Color(0xFFB8D2BE), fontWeight: FontWeight.w800, fontSize: 11))),
                    const SizedBox(height: 12),
                    if (room.players.isEmpty)
                      const Padding(padding: EdgeInsets.all(18), child: Text('هنوز بازیکنی وارد نشده است.', style: TextStyle(color: AppTheme.muted)))
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: room.maxPlayers,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: .9),
                        itemBuilder: (context, index) => index < room.players.length
                            ? _playerSeat(room.players[index], room.phase)
                            : Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: AppTheme.surface.withValues(alpha: .45),
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(color: const Color(0xFF353844)),
                                ),
                                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Container(
                                    width: 52, height: 52,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppTheme.surfaceAlt,
                                      border: Border.all(color: Colors.white12, width: 1.5),
                                    ),
                                    child: const Icon(Icons.add_rounded, color: AppTheme.muted, size: 25),
                                  ),
                                  const SizedBox(height: 7),
                                  const Text('صندلی خالی', style: TextStyle(fontSize: 10, color: AppTheme.muted)),
                                  const SizedBox(height: 4),
                                  const Text('در انتظار', style: TextStyle(fontSize: 9, color: AppTheme.muted)),
                                ]),
                              ),
                      ),
                  ]),
                ),
                const SizedBox(height: 18),
                if (isLobby && isHost)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF30333E))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('آماده شروع هستی؟', style: TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 5),
                      const Text('بازیکنان باید وضعیت آمادگی خود را مشخص کنند.', style: TextStyle(color: AppTheme.muted, fontSize: 10)),
                      const SizedBox(height: 10),
                      ...room.players.where((p) => !p.isHost).map((player) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.person_outline, color: AppTheme.accent),
                        title: Text(player.displayName, style: const TextStyle(fontSize: 12)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          TextButton(onPressed: () => _run(context, () => notifier.setReady(roomId, player.id, !player.isReady)), child: Text(player.isReady ? 'لغو آمادگی' : 'آماده‌ام')),
                          IconButton(tooltip: 'حذف بازیکن', onPressed: () => _run(context, () => notifier.removePlayer(roomId, 'local-host', player.id)), icon: const Icon(Icons.person_remove_alt_1, size: 18, color: Colors.redAccent)),
                        ]),
                      )),
                    ]),
                  ),
                const SizedBox(height: 14),
                if (isLobby && isHost)
                  SizedBox(height: 52, child: FilledButton.icon(
                    onPressed: () => _run(context, () => notifier.startGame(roomId, 'local-host')),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('شروع بازی • حداقل ۴ نفر', style: TextStyle(fontWeight: FontWeight.w900)),
                    style: FilledButton.styleFrom(backgroundColor: AppTheme.accent, foregroundColor: const Color(0xFF211A12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  )),
                if (!isHost && isLobby)
                  const Text('در انتظار شروع بازی توسط میزبان هستید.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                if (room.phase == GamePhase.night)
                  FilledButton(onPressed: () => _run(context, () => notifier.beginDay(roomId)), child: const Text('پایان شب و شروع روز (آزمایشی)')),
                if (room.phase == GamePhase.dayDiscussion)
                  FilledButton(onPressed: () => _run(context, () => notifier.beginVoting(roomId)), child: const Text('شروع رأی‌گیری')),
                if (room.phase == GamePhase.dayVoting)
                  FilledButton(onPressed: () => _run(context, () => notifier.finishVoting(roomId, const {})), child: const Text('پایان رأی‌گیری بدون رأی (آزمایشی)')),
                if (room.phase == GamePhase.finished)
                  const Text('بازی به پایان رسیده است.', textAlign: TextAlign.center),
                const SizedBox(height: 14),
                const Text('این لابی فعلاً فقط روی همین دستگاه آزمایشی است. کد دعوت هنوز بین دستگاه‌ها کار نمی‌کند تا اتصال آنلاین فعال شود.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 10, height: 1.7)),
              ])),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoPill(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 5),
    decoration: BoxDecoration(color: Colors.black.withValues(alpha: .17), borderRadius: BorderRadius.circular(12)),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 13, color: AppTheme.accent), const SizedBox(width: 5), Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)))]),
  );
}
