import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/mafia_bottom_navigation.dart';
import '../data/online_room_service.dart';

class RoomsScreen extends ConsumerStatefulWidget {
  const RoomsScreen({super.key});

  @override
  ConsumerState<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends ConsumerState<RoomsScreen> {
  final _search = TextEditingController();
  String _filter = 'همه';
  late Future<List<Map<String, dynamic>>> _roomsFuture;
  OnlineRoomService? _service;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (AppConfig.hasSupabase) {
      _service = OnlineRoomService(Supabase.instance.client);
      _roomsFuture = _service!.loadPublicRooms();
    } else {
      _roomsFuture = Future.value(const []);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reload() {
    if (_service == null) return;
    setState(() => _roomsFuture = _service!.loadPublicRooms());
  }

  Future<void> _createRoom() async {
    if (_service == null) {
      _showMessage('اتصال Supabase تنظیم نشده است.');
      return;
    }
    if (Supabase.instance.client.auth.currentUser == null) {
      context.push('/auth');
      return;
    }

    final titleController = TextEditingController();
    var maxPlayers = 12;
    var isPrivate = true;
    final settings = await showDialog<Map<String, Object>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('ساخت اتاق جدید'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: titleController,
              autofocus: true,
              maxLength: 32,
              decoration: const InputDecoration(labelText: 'نام اتاق'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: maxPlayers,
              decoration: const InputDecoration(labelText: 'ظرفیت بازیکنان'),
              items: [4, 6, 8, 10, 12, 14, 16, 18, 20]
                  .map((n) => DropdownMenuItem(value: n, child: Text('$n نفر')))
                  .toList(),
              onChanged: (value) {
                if (value != null) setDialogState(() => maxPlayers = value);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('اتاق خصوصی'),
              value: isPrivate,
              onChanged: (value) => setDialogState(() => isPrivate = value),
            ),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                if (title.isNotEmpty) {
                  Navigator.pop(dialogContext, {
                    'title': title,
                    'maxPlayers': maxPlayers,
                    'isPrivate': isPrivate,
                  });
                }
              },
              child: const Text('ساخت اتاق'),
            ),
          ],
        ),
      ),
    );
    final roomName = titleController.text.trim();
    titleController.dispose();
    if (settings == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final result = await _service!.createRoom(
        roomName: roomName,
        maxPlayers: settings['maxPlayers']! as int,
        isPrivate: settings['isPrivate']! as bool,
      );
      final roomId = result['room_id']?.toString();
      if (roomId == null || roomId.isEmpty) {
        throw StateError('شناسه اتاق از سرور دریافت نشد.');
      }
      if (mounted) context.push('/rooms/$roomId');
    } catch (error) {
      _showMessage('ساخت اتاق ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinByCode() async {
    if (_service == null) {
      _showMessage('اتصال Supabase تنظیم نشده است.');
      return;
    }
    if (Supabase.instance.client.auth.currentUser == null) {
      context.push('/auth');
      return;
    }

    final codeController = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ورود با کد اتاق'),
        content: TextField(
          controller: codeController,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          maxLength: 8,
          decoration: const InputDecoration(labelText: 'کد ۸ کاراکتری اتاق'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () {
              final value = codeController.text.trim().toUpperCase();
              if (value.length == 8) Navigator.pop(dialogContext, value);
            },
            child: const Text('ورود'),
          ),
        ],
      ),
    );
    codeController.dispose();
    if (code == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final roomId = await _service!.joinByCode(code);
      if (mounted) context.push('/rooms/$roomId');
    } catch (error) {
      _showMessage('ورود به اتاق ناموفق بود: $error');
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
    return Scaffold(
      bottomNavigationBar: const MafiaBottomNavigation(currentIndex: 1),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _createRoom,
        backgroundColor: AppTheme.accent,
        foregroundColor: const Color(0xFF211A12),
        icon: const Icon(Icons.add_rounded),
        label: const Text('ساخت اتاق'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _reload(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(children: [
                      IconButton(
                        onPressed: () => context.go('/'),
                        icon: const Icon(Icons.arrow_forward_rounded),
                      ),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('اتاق‌های بازی', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
                            SizedBox(height: 3),
                            Text('اتاق بساز یا با کد دعوت وارد شو', style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _busy ? null : _joinByCode,
                        tooltip: 'ورود با کد',
                        icon: const Icon(Icons.key_rounded, color: AppTheme.accent),
                      ),
                    ]),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [Color(0xFF49382A), Color(0xFF24212A), Color(0xFF191B23)],
                        ),
                        border: Border.all(color: AppTheme.accent.withValues(alpha: .38)),
                      ),
                      child: Row(children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('میز بازی منتظر توست', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                              SizedBox(height: 5),
                              Text('با دوستانت جمع شو و یک اتاق آنلاین بساز.', style: TextStyle(color: Color(0xFFD0C7B9), fontSize: 11, height: 1.7)),
                            ],
                          ),
                        ),
                        const Icon(Icons.meeting_room_rounded, size: 58, color: AppTheme.accent),
                      ]),
                    ),
                    const SizedBox(height: 13),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _joinByCode,
                        icon: const Icon(Icons.key_rounded),
                        label: const Text('ورود به اتاق با کد دعوت'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'جست‌وجوی نام اتاق',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: AppTheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 8,
                      children: ['همه', 'خصوصی نیست'].map((item) => ChoiceChip(
                        label: Text(item),
                        selected: _filter == item,
                        onSelected: (_) => setState(() => _filter = item),
                      )).toList(),
                    ),
                    const SizedBox(height: 18),
                    Row(children: [
                      const Expanded(child: Text('اتاق‌های عمومی در انتظار', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
                      IconButton(onPressed: _reload, icon: const Icon(Icons.refresh_rounded)),
                    ]),
                    const SizedBox(height: 8),
                    if (!AppConfig.hasSupabase)
                      const Text('برای استفاده از اتاق آنلاین، تنظیمات Supabase لازم است.', style: TextStyle(color: AppTheme.muted))
                    else
                      FutureBuilder<List<Map<String, dynamic>>>(
                        future: _roomsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.all(28),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          if (snapshot.hasError) {
                            return Text('دریافت اتاق‌ها ناموفق بود: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent));
                          }
                          final rooms = snapshot.data ?? const <Map<String, dynamic>>[];
                          final query = _search.text.trim().toLowerCase();
                          final visible = rooms.where((room) {
                            final name = (room['room_name'] ?? '').toString().toLowerCase();
                            return name.contains(query);
                          }).toList();

                          if (visible.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Column(children: [
                                Icon(Icons.search_off_rounded, size: 38, color: AppTheme.muted),
                                SizedBox(height: 8),
                                Text('اتاق عمومی فعالی پیدا نشد.'),
                                SizedBox(height: 4),
                                Text('می‌توانی اتاق جدید بسازی یا با کد دعوت وارد شوی.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                              ]),
                            );
                          }

                          return Column(
                            children: visible.map((room) {
                              final id = room['id'].toString();
                              final name = (room['room_name'] ?? 'اتاق مافیا').toString();
                              final capacity = room['max_players'] ?? 0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 9),
                                child: Material(
                                  color: AppTheme.surface,
                                  borderRadius: BorderRadius.circular(17),
                                  child: InkWell(
                                    onTap: () => context.push('/rooms/$id'),
                                    borderRadius: BorderRadius.circular(17),
                                    child: ListTile(
                                      leading: const CircleAvatar(
                                        backgroundColor: Color(0x223DBB83),
                                        child: Icon(Icons.groups_rounded, color: AppTheme.accent),
                                      ),
                                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                                      subtitle: Text('ظرفیت $capacity نفر • عمومی • در انتظار'),
                                      trailing: const Icon(Icons.chevron_left_rounded),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    if (_busy) const Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
