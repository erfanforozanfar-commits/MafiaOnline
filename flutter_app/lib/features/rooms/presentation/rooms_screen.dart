import 'package:flutter/material.dart';
import '../../game/domain/game_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/mafia_bottom_navigation.dart';
import '../data/room_controller.dart';

class RoomsScreen extends ConsumerStatefulWidget {
  const RoomsScreen({super.key});

  @override
  ConsumerState<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends ConsumerState<RoomsScreen> {
  final _search = TextEditingController();
  String _filter = 'همه';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _createRoom() async {
    final titleController = TextEditingController();
    var maxPlayers = 12;
    var isPrivate = true;
    var scenario = 'کلاسیک';
    final settings = await showDialog<Map<String, Object>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('ساخت اتاق جدید'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: titleController, autofocus: true, maxLength: 32,
                decoration: const InputDecoration(labelText: 'نام اتاق', hintText: 'دورهمی دوستان')),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: maxPlayers,
                decoration: const InputDecoration(labelText: 'ظرفیت بازیکنان'),
                items: [4, 6, 8, 10, 12, 14, 16].map((n) => DropdownMenuItem(value: n, child: Text('$n نفر'))).toList(),
                onChanged: (value) { if (value != null) setDialogState(() => maxPlayers = value); },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: scenario,
                decoration: const InputDecoration(labelText: 'سناریو'),
                items: const ['کلاسیک', 'شب‌های مافیا', 'ساده'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                onChanged: (value) { if (value != null) setDialogState(() => scenario = value); },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('اتاق خصوصی'),
                subtitle: const Text('اتاق خصوصی در فهرست عمومی نمایش داده نمی‌شود.'),
                value: isPrivate,
                onChanged: (value) => setDialogState(() => isPrivate = value),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('انصراف')),
            FilledButton(onPressed: () {
              final title = titleController.text.trim();
              if (title.isNotEmpty) Navigator.pop(dialogContext, {
                'title': title, 'maxPlayers': maxPlayers, 'isPrivate': isPrivate, 'scenario': scenario,
              });
            }, child: const Text('ساخت اتاق')),
          ],
        ),
      ),
    );
    titleController.dispose();
    if (settings == null || !mounted) return;
    final room = ref.read(roomControllerProvider.notifier).createRoom(
      settings['title']! as String,
      maxPlayers: settings['maxPlayers']! as int,
      isPrivate: settings['isPrivate']! as bool,
      scenario: settings['scenario']! as String,
    );
    if (mounted) context.push('/rooms/${room.id}');
  }

  Future<void> _joinByCode() async {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final values = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ورود با کد اتاق'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: codeController, keyboardType: TextInputType.number, maxLength: 6,
            decoration: const InputDecoration(labelText: 'کد ۶ رقمی اتاق')),
          TextField(controller: nameController, maxLength: 20,
            decoration: const InputDecoration(labelText: 'نام نمایشی شما')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('انصراف')),
          FilledButton(onPressed: () {
            if (codeController.text.trim().length == 6 && nameController.text.trim().isNotEmpty) {
              Navigator.pop(dialogContext, [codeController.text.trim(), nameController.text.trim()]);
            }
          }, child: const Text('ورود')),
        ],
      ),
    );
    codeController.dispose();
    nameController.dispose();
    if (values == null || !mounted) return;
    try {
      final room = ref.read(roomControllerProvider.notifier).joinByCode(values[0], values[1]);
      if (mounted) context.push('/rooms/${room.id}');
    } on GameRuleException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(roomControllerProvider);
    final visible = rooms.where((room) {
      final matchesText = room.title.toLowerCase().contains(_search.text.trim().toLowerCase());
      final matchesFilter = _filter == 'همه' ||
          (_filter == 'در انتظار' && room.phase.name == 'lobby') ||
          (_filter == 'در حال بازی' && room.phase.name != 'lobby' && room.phase.name != 'finished');
      return !room.isPrivate && matchesText && matchesFilter;
    }).toList();

    return Scaffold(
      bottomNavigationBar: const MafiaBottomNavigation(currentIndex: 1),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createRoom,
        backgroundColor: AppTheme.accent,
        foregroundColor: const Color(0xFF211A12),
        icon: const Icon(Icons.add_rounded),
        label: const Text('ساخت اتاق', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
              sliver: SliverList(delegate: SliverChildListDelegate([
                Row(children: [
                  IconButton(onPressed: () => context.go('/'), icon: const Icon(Icons.arrow_forward_rounded)),
                  const SizedBox(width: 4),
                  const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('اتاق‌های بازی', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
                    SizedBox(height: 3),
                    Text('اتاق موردعلاقه‌ات را پیدا کن یا بساز', style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                  ])),
                  IconButton(onPressed: _joinByCode, tooltip: 'ورود با کد', icon: const Icon(Icons.key_rounded, color: AppTheme.accent)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(13)),
                    child: Row(children: [const Icon(Icons.circle, size: 7, color: Color(0xFF62C68A)), const SizedBox(width: 6), Text('${rooms.length} اتاق', style: const TextStyle(fontSize: 11))]),
                  ),
                ]),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF49382A), Color(0xFF24212A), Color(0xFF191B23)]),
                    border: Border.all(color: AppTheme.accent.withValues(alpha: .38)),
                  ),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('میز بازی منتظر توست', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 5),
                      const Text('با دوستانت جمع شو و یک سناریو شروع کن.', style: TextStyle(color: Color(0xFFD0C7B9), fontSize: 11, height: 1.7)),
                      const SizedBox(height: 13),
                      FilledButton.icon(onPressed: _createRoom, icon: const Icon(Icons.add, size: 18), label: const Text('ایجاد اتاق'), style: FilledButton.styleFrom(backgroundColor: AppTheme.accent, foregroundColor: const Color(0xFF211A12))),
                    ])),
                    const SizedBox(width: 8),
                    const Icon(Icons.meeting_room_rounded, size: 62, color: AppTheme.accent),
                  ]),
                ),
                const SizedBox(height: 14),
                SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: _joinByCode, icon: const Icon(Icons.key_rounded), label: const Text('ورود به اتاق با کد'))),
                const SizedBox(height: 14),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'جست‌وجوی نام اتاق',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: AppTheme.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 15),
                Wrap(spacing: 8, children: ['همه', 'در انتظار', 'در حال بازی'].map((item) => ChoiceChip(
                  label: Text(item),
                  selected: _filter == item,
                  onSelected: (_) => setState(() => _filter = item),
                  selectedColor: AppTheme.accent.withValues(alpha: .22),
                  side: BorderSide(color: _filter == item ? AppTheme.accent : const Color(0xFF363945)),
                  labelStyle: TextStyle(color: _filter == item ? AppTheme.accent : AppTheme.text, fontSize: 11, fontWeight: FontWeight.w700),
                )).toList()),
                const SizedBox(height: 18),
                Row(children: [
                  const Expanded(child: Text('اتاق‌های موجود', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
                  Text('${visible.length} مورد', style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                ]),
                const SizedBox(height: 10),
                if (visible.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 18),
                    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF30333E))),
                    child: Column(children: [
                      const Icon(Icons.search_off_rounded, size: 42, color: AppTheme.muted),
                      const SizedBox(height: 10),
                      Text(rooms.isEmpty ? 'هنوز اتاقی ساخته نشده' : 'اتاقی با این مشخصات پیدا نشد', style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 5),
                      const Text('اولین اتاق را بساز و دوستانت را دعوت کن.', style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                      const SizedBox(height: 13),
                      OutlinedButton.icon(onPressed: _createRoom, icon: const Icon(Icons.add), label: const Text('ساخت اتاق')),
                    ]),
                  )
                else
                  ...visible.map((room) {
                    final isLobby = room.phase.name == 'lobby';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          onTap: () => context.push('/rooms/${room.id}'),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF30333E))),
                            child: Row(children: [
                              Container(width: 48, height: 48, decoration: BoxDecoration(color: AppTheme.accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.groups_rounded, color: AppTheme.accent, size: 26)),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(room.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                                const SizedBox(height: 5),
                                Text('${room.players.length}/${room.maxPlayers} نفر  •  ${room.isPrivate ? 'خصوصی' : 'عمومی'}  •  ${isLobby ? 'لابی انتظار' : room.phase.name == 'finished' ? 'پایان‌یافته' : 'مسابقه فعال'}', style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
                              ])),
                              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: (isLobby ? const Color(0xFF62C68A) : AppTheme.accent).withValues(alpha: .13), borderRadius: BorderRadius.circular(20)), child: Text(isLobby ? 'آماده‌سازی' : 'در جریان', style: TextStyle(color: isLobby ? const Color(0xFF82D9A5) : AppTheme.accent, fontSize: 9, fontWeight: FontWeight.w800))),
                                const SizedBox(height: 7),
                                const Icon(Icons.chevron_left_rounded, color: AppTheme.muted),
                              ]),
                            ]),
                          ),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 8),
                const Text('توجه: ساخت و ورود به اتاق در این مرحله آزمایشی و محلی است؛ اتصال آنلاین هنوز لازم است.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 10, height: 1.7)),
              ])),
            ),
          ],
        ),
      ),
    );
  }
}
