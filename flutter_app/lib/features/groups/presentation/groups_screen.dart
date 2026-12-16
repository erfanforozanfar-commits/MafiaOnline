import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/group_models.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  GroupMembershipMode _membershipMode = GroupMembershipMode.approval;
  final _groupName = TextEditingController();
  final _supportMessage = TextEditingController();
  final List<GroupCreationRequest> _localRequests = [];
  bool _showRequestForm = false;

  @override
  void dispose() {
    _groupName.dispose();
    _supportMessage.dispose();
    super.dispose();
  }

  void _submitCreationRequest() {
    final name = _groupName.text.trim();
    if (name.length < 3 || name.length > 24) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نام گروه باید بین ۳ تا ۲۴ نویسه باشد.')),
      );
      return;
    }
    setState(() {
      _localRequests.insert(0, GroupCreationRequest(
        groupName: name,
        requestedBy: 'کاربر فعلی',
        createdAt: DateTime.now(),
      ));
      _groupName.clear();
      _showRequestForm = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('درخواست به‌صورت پیش‌نویس محلی ثبت شد؛ ارسال واقعی پس از اتصال سرور فعال می‌شود.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('گروه‌ها')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF49382A), Color(0xFF24212A)],
              ),
              border: Border.all(color: AppTheme.accent.withValues(alpha: .4)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.groups_rounded, color: AppTheme.accent, size: 34),
                SizedBox(height: 10),
                Text('باشگاه بازیکنان', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text('هر گروه حداکثر ۵۰۰ عضو دارد. ساخت گروه پس از بررسی و تأیید پشتیبانی انجام می‌شود.',
                  style: TextStyle(color: Color(0xFFD8C9B0), height: 1.8, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => setState(() => _showRequestForm = !_showRequestForm),
            icon: const Icon(Icons.add),
            label: const Text('درخواست ساخت گروه'),
          ),
          if (_showRequestForm) ...[
            const SizedBox(height: 12),
            _panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('درخواست ایجاد گروه', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _groupName,
                    maxLength: 24,
                    decoration: const InputDecoration(labelText: 'نام پیشنهادی گروه'),
                  ),
                  const SizedBox(height: 8),
                  const Text('پس از تأیید پشتیبانی، سازنده به‌عنوان مدیر گروه تعیین می‌شود.',
                    style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.7)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: OutlinedButton(
                        onPressed: () => setState(() => _showRequestForm = false),
                        child: const Text('انصراف'),
                      )),
                      const SizedBox(width: 8),
                      Expanded(child: FilledButton(
                        onPressed: _submitCreationRequest,
                        child: const Text('ثبت پیش‌نویس'),
                      )),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          const Text('قوانین و اختیارات گروه', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          _panel(
            child: Column(
              children: const [
                _RuleTile(icon: Icons.admin_panel_settings_outlined, title: 'مدیر گروه', subtitle: 'سازنده گروه مدیر است؛ انتخاب معاون با درخواست و تأیید پشتیبانی انجام می‌شود.'),
                Divider(height: 18),
                _RuleTile(icon: Icons.people_alt_outlined, title: 'ظرفیت اعضا', subtitle: 'حداکثر ۵۰۰ عضو در هر گروه.'),
                Divider(height: 18),
                _RuleTile(icon: Icons.palette_outlined, title: 'رنگ تگ گروه', subtitle: 'تغییر رنگ تگ فقط در اختیار مدیر گروه است.'),
                Divider(height: 18),
                _RuleTile(icon: Icons.verified_user_outlined, title: 'نام گروه', subtitle: 'تغییر نام گروه نیازمند تأیید پشتیبانی است.'),
                Divider(height: 18),
                _RuleTile(icon: Icons.forum_outlined, title: 'پیام‌رسان گروه', subtitle: 'گروه‌ها قابلیت گفت‌وگوی گروهی ندارند.'),
                Divider(height: 18),
                _RuleTile(icon: Icons.lock_outline, title: 'مالکیت گروه', subtitle: 'مالکیت گروه قابل واگذاری نیست.'),
                Divider(height: 18),
                _RuleTile(icon: Icons.pause_circle_outline, title: 'گروه غیرفعال', subtitle: 'اعضا و تگ‌ها باقی می‌مانند، اما ساخت اتاق و انجام بازی در گروه متوقف می‌شود.'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('روش عضویت گروه', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          _panel(
            child: Column(
              children: [
                RadioListTile<GroupMembershipMode>(
                  value: GroupMembershipMode.open,
                  groupValue: _membershipMode,
                  onChanged: (value) => setState(() => _membershipMode = value!),
                  title: const Text('عضویت آزاد'),
                  subtitle: const Text('بازیکنان بدون تأیید مدیر عضو می‌شوند.'),
                  activeColor: AppTheme.accent,
                ),
                RadioListTile<GroupMembershipMode>(
                  value: GroupMembershipMode.approval,
                  groupValue: _membershipMode,
                  onChanged: (value) => setState(() => _membershipMode = value!),
                  title: const Text('عضویت با درخواست'),
                  subtitle: const Text('مدیر یا معاون درخواست را قبول یا رد می‌کند.'),
                  activeColor: AppTheme.accent,
                ),
                const Text('این انتخاب فعلاً نمایشی است و پس از اتصال به سرور روی گروه ذخیره خواهد شد.',
                  style: TextStyle(color: AppTheme.muted, fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('درخواست‌های این دستگاه', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          if (_localRequests.isEmpty)
            _panel(child: const Text('هنوز پیش‌نویس درخواستی ثبت نشده است.', style: TextStyle(color: AppTheme.muted)))
          else
            ..._localRequests.map((request) => _panel(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.hourglass_top, color: AppTheme.accent),
                title: Text(request.groupName),
                subtitle: const Text('پیش‌نویس محلی • هنوز برای پشتیبانی ارسال نشده'),
              ),
            )),
          const SizedBox(height: 12),
          const Text('مدیریت عضویت، تأیید درخواست‌ها، اخراج عضو و کنترل فعال/غیرفعال‌بودن گروه پس از اتصال امن به سرور فعال می‌شوند.',
            style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.8)),
        ],
      ),
    );
  }

  Widget _panel({required Widget child}) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFF30333E)),
    ),
    child: child,
  );
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: AppTheme.accent, size: 21),
      const SizedBox(width: 10),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.7)),
        ],
      )),
    ],
  );
}
