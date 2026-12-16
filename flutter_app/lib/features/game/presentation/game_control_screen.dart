import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/joker_scenario_settings.dart';

class GameControlScreen extends StatefulWidget {
  const GameControlScreen({super.key});

  @override
  State<GameControlScreen> createState() => _GameControlScreenState();
}

class _GameControlScreenState extends State<GameControlScreen> {
  final Set<JokerRole> _roles = Set.of(const JokerScenarioSettings().enabledRoles);
  bool _firstIntroNightAbilities = false;

  static const _roleNames = <JokerRole, String>{
    JokerRole.joker: 'جوکر',
    JokerRole.mafiaBoss: 'رئیس مافیا',
    JokerRole.natasha: 'ناتاشا',
    JokerRole.nato: 'ناتو',
    JokerRole.terrorist: 'تروریست',
    JokerRole.detective: 'کارآگاه',
    JokerRole.doctor: 'پزشک',
    JokerRole.sniper: 'اسنایپر',
    JokerRole.invulnerable: 'رویین‌تن',
    JokerRole.priest: 'کشیش',
    JokerRole.freemason: 'فراماسون',
    JokerRole.gunner: 'تفنگدار',
    JokerRole.cowboy: 'کابوی',
    JokerRole.judge: 'قاضی',
    JokerRole.commander: 'فرمانده',
    JokerRole.citizen: 'شهروند ساده',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تنظیمات بازی و گردانندگی')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _section(
          title: 'سناریوی جوکر',
          subtitle: 'نقش‌های قابل استفاده در این سناریو',
          child: Column(children: [
            ...JokerRole.values.map((role) => CheckboxListTile(
              value: _roles.contains(role),
              onChanged: (value) => setState(() {
                if (value == true) {
                  _roles.add(role);
                } else {
                  _roles.remove(role);
                }
              }),
              activeColor: AppTheme.accent,
              title: Text(_roleNames[role]!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
            )),
            const Divider(),
            SwitchListTile(
              value: _firstIntroNightAbilities,
              onChanged: (value) => setState(() => _firstIntroNightAbilities = value),
              title: const Text('فعال‌بودن قابلیت‌ها در شب معارفه اول'),
              subtitle: const Text('طبق قانون فعلی سناریو، این گزینه باید خاموش بماند.'),
              activeColor: AppTheme.accent,
            ),
            const Text('تنظیمات این صفحه فعلاً پیش‌نمایش محلی است و برای مسابقه واقعی ذخیره یا اعمال نمی‌شود.',
              style: TextStyle(color: AppTheme.muted, fontSize: 10, height: 1.7)),
          ]),
        ),
        const SizedBox(height: 14),
        _section(
          title: 'اختیارات گرداننده اول و دوم',
          subtitle: 'گرداننده اول اختیارات کامل‌تری دارد.',
          child: Column(children: const [
            _PermissionRow(action: 'شروع مسابقه', first: true, second: false),
            _PermissionRow(action: 'اخراج بازیکن', first: true, second: false),
            _PermissionRow(action: 'توقف و ادامه مسابقه', first: true, second: true),
            _PermissionRow(action: 'مشاهده نقش‌ها', first: true, second: true),
            _PermissionRow(action: 'تغییر فازهای بازی', first: true, second: true),
            _PermissionRow(action: 'مدیریت میکروفن‌ها', first: true, second: true),
            _PermissionRow(action: 'پایان‌دادن به بازی', first: true, second: true),
            _PermissionRow(action: 'حذف یا زنده‌کردن بازیکن', first: true, second: true),
          ]),
        ),
        const SizedBox(height: 14),
        _section(
          title: 'تعیین گرداننده‌ها',
          subtitle: 'سازنده اتاق، مدیر گروه یا معاون گروه می‌تواند گرداننده‌ها را تعیین کند.',
          child: const Text('انتخاب اشخاص و ثبت انتصاب پس از اتصال به سرویس بازی و بررسی مجوزها فعال می‌شود.',
            style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.8)),
        ),
        const SizedBox(height: 14),
        _section(
          title: 'ثبت رویدادهای مدیریتی',
          subtitle: 'برای پیگیری و جلوگیری از سوءاستفاده',
          child: const Text('تغییر فاز، توقف یا ادامه، مدیریت میکروفن، اخراج، حذف، زنده‌کردن و پایان بازی باید در گزارش مسابقه ثبت شوند. ثبت نهایی گزارش در سرور انجام خواهد شد.',
            style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.8)),
        ),
      ],
    ),
  );

  Widget _section({required String title, required String subtitle, required Widget child}) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF30333E)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
          const SizedBox(height: 12),
          child,
        ]),
      );
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({required this.action, required this.first, required this.second});
  final String action;
  final bool first;
  final bool second;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [
      Expanded(child: Text(action, style: const TextStyle(fontSize: 11))),
      SizedBox(width: 68, child: _access(first)),
      SizedBox(width: 68, child: _access(second)),
    ]),
  );

  Widget _access(bool allowed) => Text(
    allowed ? 'دارد' : 'ندارد',
    textAlign: TextAlign.center,
    style: TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      color: allowed ? AppTheme.accent : AppTheme.muted,
    ),
  );
}
