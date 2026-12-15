import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../game/presentation/game_visuals.dart';
import '../data/online_room_service.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({required this.roomId, super.key});

  final String roomId;

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  OnlineRoomService? _service;
  StreamSubscription<OnlineRoomSnapshot>? _subscription;
  OnlineRoomSnapshot? _snapshot;
  Object? _error;
  bool _busy = false;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    if (!AppConfig.hasSupabase) {
      _error = StateError('تنظیمات Supabase موجود نیست.');
      return;
    }
    final client = Supabase.instance.client;
    _service = OnlineRoomService(client);
    _currentUserId = client.auth.currentUser?.id;
    if (_currentUserId == null) {
      _error = StateError('برای مشاهده لابی ابتدا وارد حساب کاربری شو.');
      return;
    }
    _subscription = _service!.watchRoom(widget.roomId).listen(
      (snapshot) {
        if (mounted) setState(() {
          _snapshot = snapshot;
          _error = null;
        });
      },
      onError: (Object error) {
        if (mounted) setState(() => _error = error);
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _setReady(bool ready) async {
    if (_service == null) return;
    setState(() => _busy = true);
    try {
      await _service!.setReady(widget.roomId, ready);
    } catch (error) {
      _showMessage('ثبت وضعیت آمادگی ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startMatch() async {
    if (_service == null || _busy) return;
    setState(() => _busy = true);
    try {
      final matchId = await _service!.startMatch(widget.roomId);
      if (!mounted) return;
      _showMessage('مسابقه ساخته شد. شناسه: $matchId');
      context.go('/match', extra: {'matchId': matchId, 'roomId': widget.roomId});
    } catch (error) {
      _showMessage('شروع مسابقه ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    if (snapshot == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('لابی بازی')),
        body: Center(
          child: _error == null
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('دریافت اطلاعات اتاق ناموفق بود: $_error', textAlign: TextAlign.center),
                ),
        ),
      );
    }

    final room = snapshot.room;
    final players = snapshot.players;
    final currentId = _currentUserId;
    final hostId = room['created_by']?.toString();
    final isHost = currentId != null && currentId == hostId;
    final me = players.where((p) => p['user_id'].toString() == currentId).firstOrNull;
    final isReady = me?['is_ready'] == true;
    final maxPlayers = (room['max_players'] as num?)?.toInt() ?? 10;
    final roomName = (room['room_name'] ?? 'اتاق مافیا').toString();
    final roomCode = (room['room_code'] ?? '').toString();
    final isPrivate = room['visibility'] == 'private';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_forward_rounded),
                    ),
                    const Expanded(child: Text('میز بازی آنلاین', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900))),
                    Icon(isPrivate ? Icons.lock_outline : Icons.public, color: AppTheme.accent),
                  ]),
                  const SizedBox(height: 12),
                  const MafiaSceneBanner(
                    isNight: false,
                    title: 'شهر مافیا',
                    subtitle: 'بازیکنان در حال پیوستن به میز هستند',
                    height: 145,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [Color(0xFF49382A), Color(0xFF25212A), Color(0xFF191B23)],
                      ),
                      border: Border.all(color: AppTheme.accent.withValues(alpha: .42)),
                    ),
                    child: Column(children: [
                      const Icon(Icons.theater_comedy_rounded, size: 38, color: AppTheme.accent),
                      const SizedBox(height: 8),
                      Text(roomName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      Text(isPrivate ? 'اتاق خصوصی • لابی انتظار' : 'اتاق عمومی • لابی انتظار', style: const TextStyle(color: Color(0xFFD8C9B0), fontSize: 11)),
                      const SizedBox(height: 14),
                      Row(children: [
                        Expanded(child: _infoPill(Icons.groups_rounded, '${players.length}/$maxPlayers نفر')),
                        const SizedBox(width: 8),
                        Expanded(child: _infoPill(Icons.flag_outlined, 'در انتظار')),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF30333E)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.vpn_key_rounded, color: AppTheme.accent, size: 18),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('کد دعوت اتاق', style: TextStyle(color: AppTheme.muted, fontSize: 10)),
                            Text(roomCode, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 16)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'کپی کد',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: roomCode));
                          _showMessage('کد دعوت کپی شد.');
                        },
                        icon: const Icon(Icons.copy_rounded),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  Row(children: [
                    const Expanded(child: Text('صندلی‌های بازیکنان', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900))),
                    Text('${players.length} نفر', style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                  ]),
                  const SizedBox(height: 11),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF171A22),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFF30333E)),
                    ),
                    child: Column(children: [
                      Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF29362F),
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(color: const Color(0xFF54745F).withValues(alpha: .6)),
                        ),
                        child: const Text('میز گفت‌وگوی شهر', style: TextStyle(color: Color(0xFFB8D2BE), fontWeight: FontWeight.w800, fontSize: 11)),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: maxPlayers,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: .9,
                        ),
                        itemBuilder: (context, index) {
                          if (index >= players.length) {
                            return Container(
                              decoration: BoxDecoration(
                                color: AppTheme.surface.withValues(alpha: .45),
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(color: const Color(0xFF353844)),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_circle_outline, color: AppTheme.muted, size: 34),
                                  SizedBox(height: 7),
                                  Text('صندلی خالی', style: TextStyle(fontSize: 10, color: AppTheme.muted)),
                                ],
                              ),
                            );
                          }
                          final player = players[index];
                          final name = (player['username'] ?? 'بازیکن').toString();
                          final host = player['is_host'] == true;
                          final ready = player['is_ready'] == true;
                          final avatar = player['avatar_url']?.toString();
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(color: host ? AppTheme.accent.withValues(alpha: .65) : const Color(0xFF353844)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  backgroundColor: AppTheme.surfaceAlt,
                                  backgroundImage: avatar != null && avatar.isNotEmpty ? NetworkImage(avatar) : null,
                                  child: avatar == null || avatar.isEmpty
                                      ? const Icon(Icons.person_rounded, color: AppTheme.accent, size: 27)
                                      : null,
                                ),
                                const SizedBox(height: 7),
                                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(
                                  host ? 'میزبان' : ready ? 'آماده' : 'در انتظار',
                                  style: TextStyle(fontSize: 9, color: ready || host ? AppTheme.accent : AppTheme.muted),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  if (!isHost)
                    SizedBox(
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: _busy ? null : () => _setReady(!isReady),
                        icon: Icon(isReady ? Icons.close_rounded : Icons.check_rounded),
                        label: Text(isReady ? 'لغو آمادگی' : 'من آماده‌ام'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          foregroundColor: const Color(0xFF211A12),
                        ),
                      ),
                    )
                  else
                    Column(children: [
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton.icon(
                          onPressed: !_busy &&
                                  players.length >= 10 &&
                                  players.isNotEmpty &&
                                  players.every((player) => player['is_ready'] == true)
                              ? _startMatch
                              : null,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('شروع مسابقه'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.accent,
                            foregroundColor: const Color(0xFF211A12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        players.length < 10
                            ? 'برای شروع، حداقل ۱۰ بازیکن لازم است.'
                            : players.any((player) => player['is_ready'] != true)
                                ? 'برای شروع، همه بازیکنان باید آماده باشند.'
                                : 'همه بازیکنان آماده‌اند؛ می‌توانی مسابقه را شروع کنی.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.7),
                      ),
                    ]),
                  const SizedBox(height: 12),
                  if (_busy) const Center(child: CircularProgressIndicator()),
                  const Text(
                    'تغییر اعضا و وضعیت آمادگی از طریق Supabase Realtime همگام می‌شود.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.muted, fontSize: 10, height: 1.7),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoPill(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 5),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: .17),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 13, color: AppTheme.accent),
        const SizedBox(width: 5),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700))),
      ],
    ),
  );
}
