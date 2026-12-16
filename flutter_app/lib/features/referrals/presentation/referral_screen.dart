import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('کدهای رفرال')),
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
              Icon(Icons.confirmation_number_outlined, color: AppTheme.accent, size: 34),
              SizedBox(height: 10),
              Text('کد اختصاصی بازیکن', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              SizedBox(height: 7),
              Text('هر بازیکن یک کد یکتا و دائمی دارد. این کد پس از ایجاد قابل تغییر یا صدور مجدد نیست.',
                style: TextStyle(color: Color(0xFFD8C9B0), height: 1.8, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _CodeCard(
          title: 'کد رفرال بازیکن',
          subtitle: 'پس از اتصال حساب و ایجاد کد در سرور نمایش داده می‌شود.',
          icon: Icons.person_pin_circle_outlined,
        ),
        const SizedBox(height: 12),
        _CodeCard(
          title: 'کد شناسایی گروه',
          subtitle: 'کد گروه فقط برای شناسایی گروه است و کد رفرال بازیکن محسوب نمی‌شود.',
          icon: Icons.groups_outlined,
        ),
        const SizedBox(height: 18),
        const Text('قوانین کدها', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 9),
        _rule('کد هر بازیکن یکتا و دائمی است.'),
        _rule('کد بازیکن با کد شناسایی گروه متفاوت است.'),
        _rule('کد گروه فقط هویت گروه را مشخص می‌کند.'),
        const SizedBox(height: 12),
        const Text('هنوز هیچ کدی به‌صورت آزمایشی ساخته نشده است؛ کدها باید سمت سرور و به‌صورت یکتا ایجاد شوند تا امکان جعل یا تکرار وجود نداشته باشد.',
          style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.8)),
      ],
    ),
  );

  Widget _rule(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.check_circle_outline, color: AppTheme.accent, size: 17),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 12, height: 1.6))),
    ]),
  );
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.title, required this.subtitle, required this.icon});
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFF30333E)),
    ),
    child: Row(children: [
      Icon(icon, color: AppTheme.accent, size: 26),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.6)),
      ])),
    ]),
  );
}
