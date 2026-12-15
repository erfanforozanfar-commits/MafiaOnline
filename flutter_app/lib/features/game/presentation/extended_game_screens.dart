import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/app_config.dart';
import '../data/online_match_service.dart';
import '../../../core/theme/app_theme.dart';
import 'game_visuals.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});
  static const items = [
    ('بسته شروع', '۱۰۰ سکه', 'بسته ویژه شروع بازی', Icons.card_giftcard, Color(0xFF72A58C)),
    ('قاب طلایی', '۲۵۰ سکه', 'قاب اختصاصی پروفایل', Icons.workspace_premium, AppTheme.accent),
    ('نشان کارآگاه', '۱۸۰ سکه', 'نشان ویژه بازیکن', Icons.local_police, Color(0xFF83A8C7)),
    ('تم شب مافیا', '۳۲۰ سکه', 'ظاهر تاریک و ویژه', Icons.nights_stay, Color(0xFF9C86C8)),
    ('آواتار ویژه', '۲۲۰ سکه', 'ظاهر تازه برای پروفایل', Icons.face, Color(0xFFD18C78)),
    ('نشان شهروند', '۱۵۰ سکه', 'نشان افتخاری شهر', Icons.shield, Color(0xFF79B5A7)),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('فروشگاه'), actions: [
      IconButton(onPressed: () => context.push('/wallet'), icon: const Icon(Icons.account_balance_wallet_outlined)),
    ]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const _BalanceCard(),
      const SizedBox(height: 22),
      const Text('ویترین آیتم‌ها', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 11, mainAxisSpacing: 11, childAspectRatio: .78),
        itemBuilder: (context, i) {
          final item = items[i];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFF343744))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: LinearGradient(colors: [item.$5.withValues(alpha: .28), AppTheme.surfaceAlt]),
                ),
                child: Icon(item.$4, color: item.$5, size: 43),
              )),
              const SizedBox(height: 10),
              Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              const SizedBox(height: 4),
              Text(item.$3, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
              const SizedBox(height: 9),
              Row(children: [
                const Icon(Icons.monetization_on, color: AppTheme.accent, size: 16),
                const SizedBox(width: 4),
                Text(item.$2, style: const TextStyle(color: AppTheme.accent, fontSize: 11, fontWeight: FontWeight.w900)),
              ]),
            ]),
          );
        },
      ),
      const SizedBox(height: 14),
      const _Notice(text: 'خرید و پرداخت هنوز به سرور و درگاه پرداخت متصل نیست؛ آیتم‌ها فعلاً پیش‌نمایش فروشگاه هستند.'),
    ]),
  );
}

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('کیف پول'), actions: [
      IconButton(onPressed: () => context.push('/store'), icon: const Icon(Icons.storefront_outlined)),
    ]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const _BalanceCard(),
      const SizedBox(height: 22),
      const Text('عملیات کیف پول', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      Row(children: const [
        Expanded(child: _WalletAction(icon: Icons.add_circle_outline, title: 'افزایش موجودی')),
        SizedBox(width: 10),
        Expanded(child: _WalletAction(icon: Icons.history, title: 'سوابق')),
      ]),
      const SizedBox(height: 24),
      const Text('تراکنش‌های اخیر', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      const _Transaction(icon: Icons.card_giftcard, title: 'جایزه خوش‌آمدگویی'),
      const _Transaction(icon: Icons.shopping_bag_outlined, title: 'خرید فروشگاه'),
      const SizedBox(height: 14),
      const _Notice(text: 'موجودی و سوابق آزمایشی‌اند و هنوز از سرور دریافت نمی‌شوند.'),
    ]),
  );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF735A35), Color(0xFF3B302A), Color(0xFF24232A)]),
      border: Border.all(color: AppTheme.accent.withValues(alpha: .55)),
    ),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(Icons.account_balance_wallet, color: AppTheme.accent), SizedBox(width: 8), Text('موجودی کیف پول', style: TextStyle(color: Colors.white70, fontSize: 12))]),
      SizedBox(height: 15),
      Text('۰ سکه', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
      Text('اعتبار نمایشی حساب', style: TextStyle(color: Colors.white60, fontSize: 10)),
    ]),
  );
}

class _WalletAction extends StatelessWidget {
  const _WalletAction({required this.icon, required this.title});
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 17),
    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF343744))),
    child: Column(children: [
      Icon(icon, color: AppTheme.accent, size: 25),
      const SizedBox(height: 7),
      Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
      const Text('به‌زودی', style: TextStyle(color: AppTheme.muted, fontSize: 9)),
    ]),
  );
}

class _Transaction extends StatelessWidget {
  const _Transaction({required this.icon, required this.title});
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF30333E))),
    child: ListTile(
      leading: CircleAvatar(backgroundColor: AppTheme.accent.withValues(alpha: .13), child: Icon(icon, color: AppTheme.accent, size: 20)),
      title: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      subtitle: const Text('هنوز تراکنشی ثبت نشده', style: TextStyle(color: AppTheme.muted, fontSize: 10)),
      trailing: const Text('۰', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w900)),
    ),
  );
}

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});
  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}
class _MessagesScreenState extends State<MessagesScreen> {
  final input = TextEditingController();
  final messages = <String>['به تالار گفت‌وگو خوش آمدی'];
  @override
  void dispose() { input.dispose(); super.dispose(); }
  void send() {
    final value = input.text.trim();
    if (value.isEmpty) return;
    setState(() { messages.add(value); input.clear(); });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('گفت‌وگوی بازی'), actions: [
      IconButton(onPressed: () => voiceInfo(context), icon: const Icon(Icons.headset_mic_outlined)),
    ]),
    body: Column(children: [
      Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4), padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF343744))),
        child: const Row(children: [
          Icon(Icons.graphic_eq, color: AppTheme.accent, size: 20), SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('اتاق صوتی', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
            Text('اتصال سرویس صوتی هنوز فعال نشده است.', style: TextStyle(color: AppTheme.muted, fontSize: 9)),
          ])),
        ]),
      ),
      Expanded(child: ListView.builder(
        padding: const EdgeInsets.all(15), itemCount: messages.length,
        itemBuilder: (context, i) => Align(
          alignment: i.isOdd ? Alignment.centerLeft : Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(13),
            constraints: const BoxConstraints(maxWidth: 290),
            decoration: BoxDecoration(
              color: i.isOdd ? const Color(0xFF44372B) : AppTheme.surfaceAlt,
              borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF343744)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(i.isOdd ? 'شما' : 'سیستم', style: const TextStyle(color: AppTheme.accent, fontSize: 9, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4), Text(messages[i], style: const TextStyle(fontSize: 12, height: 1.5)),
            ]),
          ),
        ),
      )),
      SafeArea(top: false, child: Container(
        padding: const EdgeInsets.fromLTRB(10, 7, 10, 9),
        decoration: const BoxDecoration(color: AppTheme.surface, border: Border(top: BorderSide(color: Color(0xFF343744)))),
        child: Row(children: [
          IconButton(onPressed: () => voiceInfo(context), icon: const Icon(Icons.mic_none, color: AppTheme.muted)),
          Expanded(child: TextField(
            controller: input, minLines: 1, maxLines: 4,
            textInputAction: TextInputAction.send, onSubmitted: (_) => send(),
            decoration: const InputDecoration(hintText: 'پیام خود را بنویس...', isDense: true),
          )),
          const SizedBox(width: 7),
          IconButton.filled(onPressed: send, icon: const Icon(Icons.send_rounded)),
        ]),
      )),
    ]),
  );
}

void voiceInfo(BuildContext context) {
  showModalBottomSheet<void>(
    context: context, backgroundColor: AppTheme.surface, showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.headset_mic, color: AppTheme.accent, size: 36),
        const SizedBox(height: 10),
        const Text('امکانات صوتی بازی', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text(
          'ظاهر کنترل‌های صوتی آماده شده است؛ اما اتصال واقعی میکروفن و اتاق صوتی به توکن امن سرور و پیکربندی LiveKit نیاز دارد. فعلاً هیچ صدایی ضبط یا ارسال نمی‌شود.',
          textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.8),
        ),
        const SizedBox(height: 14),
        const Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _VoiceStatus(icon: Icons.mic_off_outlined, label: 'میکروفن'),
          _VoiceStatus(icon: Icons.volume_up_outlined, label: 'بلندگو'),
          _VoiceStatus(icon: Icons.people_outline, label: 'اتاق صوتی'),
        ]),
      ]),
    ),
  );
}
class _VoiceStatus extends StatelessWidget {
  const _VoiceStatus({required this.icon, required this.label});
  final IconData icon; final String label;
  @override
  Widget build(BuildContext context) => Column(children: [
    CircleAvatar(backgroundColor: AppTheme.surfaceAlt, child: Icon(icon, color: AppTheme.muted)),
    const SizedBox(height: 6), Text(label, style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
  ]);
}

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});
  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}
class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String role = 'شهروند';
  static const roles = [
    ('شهروند', 'با گفت‌وگو و تحلیل به شهر کمک کن.', Icons.people_alt, Color(0xFF78A9C8)),
    ('کارآگاه', 'سرنخ‌ها را در روند بازی بررسی کن.', Icons.search, Color(0xFF82B7C7)),
    ('پزشک', 'نقش حمایتی در سناریوی بازی.', Icons.medical_services, Color(0xFF70B58D)),
    ('مافیا', 'نقش تیمی مخفی در سناریو.', Icons.visibility_off, Color(0xFFC66E70)),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('نقش‌های بازی')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const MafiaSceneBanner(isNight: true, title: 'هویت پنهان', subtitle: 'هر نقش، داستان متفاوتی دارد', height: 145),
      const SizedBox(height: 18),
      const Text('کارت نقش‌ها', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      ...roles.map((r) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: MafiaRoleCard(
          title: r.$1, description: r.$2, icon: r.$3, color: r.$4,
          isSelected: role == r.$1, onTap: () => setState(() => role = r.$1),
        ),
      )),
      const _Notice(text: 'نقش واقعی در مسابقه باید محرمانه و توسط سرور تعیین شود؛ این صفحه فقط پیش‌نمایش کارت‌هاست.'),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: () => context.go('/match'), icon: const Icon(Icons.play_arrow), label: const Text('ورود به مسابقه آزمایشی')),
    ]),
  );
}

class MatchScreen extends StatefulWidget {
  const MatchScreen({
    this.matchId,
    this.roomId,
    super.key,
  });

  final String? matchId;
  final String? roomId;

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  OnlineMatchService? _service;
  StreamSubscription<OnlineMatchSnapshot>? _subscription;
  OnlineMatchSnapshot? _snapshot;
  Object? _error;

  @override
  void initState() {
    super.initState();
    if (widget.matchId == null || widget.matchId!.isEmpty) {
      _error = StateError('شناسه مسابقه دریافت نشده است. از لابی وارد مسابقه شو.');
      return;
    }
    if (!AppConfig.hasSupabase) {
      _error = StateError('تنظیمات Supabase موجود نیست.');
      return;
    }
    _service = OnlineMatchService(Supabase.instance.client);
    _subscription = _service!.watchMatch(widget.matchId!).listen(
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

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    if (snapshot == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('میز مسابقه آنلاین')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _error == null
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.info_outline, color: AppTheme.accent, size: 34),
                      const SizedBox(height: 12),
                      Text(
                        'دریافت اطلاعات مسابقه ناموفق بود: $_error',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.muted, height: 1.7),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context.go('/rooms'),
                        child: const Text('بازگشت به اتاق‌ها'),
                      ),
                    ],
                  ),
          ),
        ),
      );
    }

    final players = snapshot.players;
    final status = (snapshot.match['status'] ?? 'started').toString();
    final startedAt = snapshot.match['started_at']?.toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('میز مسابقه آنلاین'),
        actions: [
          IconButton(
            onPressed: () => context.push('/messages'),
            icon: const Icon(Icons.chat_bubble_outline),
          ),
          IconButton(
            onPressed: () => voiceInfo(context),
            icon: const Icon(Icons.headset_mic_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: MafiaSceneBanner(
              isNight: true,
              title: 'مسابقه آغاز شد',
              subtitle: 'اطلاعات بازیکنان از سرور دریافت می‌شود',
              height: 155,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'بازیکنان مسابقه',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                ),
                Text(
                  '${players.length} نفر',
                  style: const TextStyle(color: AppTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Expanded(
            child: players.isEmpty
                ? const Center(
                    child: Text(
                      'هنوز بازیکنی برای این مسابقه ثبت نشده است.',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    itemCount: players.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: .88,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (context, index) {
                      final player = players[index];
                      final name = (player['username'] ?? 'بازیکن').toString();
                      final avatar = player['avatar_url']?.toString();
                      return Container(
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF30333E)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 27,
                              backgroundColor: AppTheme.surfaceAlt,
                              backgroundImage: avatar != null && avatar.isNotEmpty
                                  ? NetworkImage(avatar)
                                  : null,
                              child: avatar == null || avatar.isEmpty
                                  ? const Icon(Icons.person, color: AppTheme.accent, size: 28)
                                  : null,
                            ),
                            const SizedBox(height: 9),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'بازیکن',
                              style: TextStyle(color: AppTheme.muted, fontSize: 9),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              border: Border(top: BorderSide(color: Color(0xFF30333E))),
            ),
            child: Column(
              children: [
                Text(
                  'وضعیت مسابقه: $status',
                  style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w900),
                ),
                if (startedAt != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    'زمان شروع: $startedAt',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 10),
                  ),
                ],
                const SizedBox(height: 8),
                const Text(
                  'نمایش بازیکنان آنلاین فعال است. مرحله‌بندی بازی و توزیع محرمانه نقش‌ها در گام بعدی پیاده‌سازی می‌شود.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted, fontSize: 10, height: 1.7),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppTheme.surfaceAlt.withValues(alpha: .65), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF343744))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.info_outline, color: AppTheme.accent, size: 17), const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(color: AppTheme.muted, fontSize: 10, height: 1.7))),
    ]),
  );
}
