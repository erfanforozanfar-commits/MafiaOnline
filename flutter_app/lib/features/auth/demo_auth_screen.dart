import 'package:flutter/material.dart';

class DemoAuthScreen extends StatefulWidget {
  const DemoAuthScreen({super.key});

  @override
  State<DemoAuthScreen> createState() => _DemoAuthScreenState();
}

class _DemoAuthScreenState extends State<DemoAuthScreen> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  final _displayName = TextEditingController();
  final _username = TextEditingController();
  int _step = 0;
  bool _verified = false;

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    _displayName.dispose();
    _username.dispose();
    super.dispose();
  }

  void _sendDemoCode() {
    final digits = _phone.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 10 || digits.length > 13) {
      _message('شماره موبایل را درست وارد کن.');
      return;
    }
    setState(() => _step = 1);
    _message('کد آزمایشی ۱۲۳۴۵۶ است؛ پیامکی ارسال نشده است.');
  }

  void _verifyCode() {
    if (_otp.text.trim() != '123456') {
      _message('کد واردشده صحیح نیست. کد آزمایشی ۱۲۳۴۵۶ است.');
      return;
    }
    setState(() => _step = 2);
  }

  void _finishRegistration() {
    if (_displayName.text.trim().isEmpty || _username.text.trim().length < 3) {
      _message('نام نمایشی و نام کاربری حداقل ۳ حرفی را وارد کن.');
      return;
    }
    setState(() => _verified = true);
    _message('ثبت‌نام آزمایشی انجام شد؛ اطلاعات هنوز روی سرور ذخیره نشده‌اند.');
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF9B5CFF);
    const panel = Color(0xFF171220);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0812),
        appBar: AppBar(title: const Text('حساب کاربری')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF51258A), Color(0xFF21152E)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  border: Border.all(color: purple.withValues(alpha: .4)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.verified_user_rounded, color: Color(0xFFFFD166), size: 34),
                    SizedBox(height: 12),
                    Text('ساخت حساب مافیا آنلاین',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    SizedBox(height: 6),
                    Text('شماره موبایلت را تأیید کن و حساب بازیکنی بساز.',
                        style: TextStyle(color: Colors.white70, height: 1.6)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _StepTitle(number: '۱', title: 'شماره موبایل', active: _step >= 0),
              const SizedBox(height: 9),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                enabled: _step == 0,
                decoration: _decoration('مثلاً ۰۹۱۲۱۲۳۴۵۶۷', Icons.phone_android_rounded),
              ),
              if (_step == 0) ...[
                const SizedBox(height: 12),
                _PrimaryButton(label: 'دریافت کد تأیید', onPressed: _sendDemoCode),
              ],
              if (_step >= 1) ...[
                const SizedBox(height: 18),
                _StepTitle(number: '۲', title: 'کد تأیید', active: true),
                const SizedBox(height: 9),
                TextField(
                  controller: _otp,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: _decoration('کد ۶ رقمی', Icons.password_rounded),
                ),
                const Text('حالت آزمایشی: کد ثابت ۱۲۳۴۵۶ را وارد کن. پیامک واقعی ارسال نمی‌شود.',
                    style: TextStyle(color: Color(0xFFFFD166), fontSize: 11, height: 1.6)),
                const SizedBox(height: 10),
                if (_step == 1)
                  _PrimaryButton(label: 'تأیید کد', onPressed: _verifyCode),
              ],
              if (_step >= 2) ...[
                const SizedBox(height: 20),
                const _StepTitle(number: '۳', title: 'تکمیل فرم ثبت‌نام', active: true),
                const SizedBox(height: 9),
                TextField(
                  controller: _displayName,
                  decoration: _decoration('نام نمایشی', Icons.person_outline_rounded),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _username,
                  decoration: _decoration('نام کاربری (حداقل ۳ حرف)', Icons.alternate_email_rounded),
                ),
                const SizedBox(height: 14),
                if (!_verified)
                  _PrimaryButton(label: 'ساخت حساب آزمایشی', onPressed: _finishRegistration),
                if (_verified)
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF173B2D),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFF35C98A)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.check_circle, color: Color(0xFF35C98A)),
                      SizedBox(width: 9),
                      Expanded(child: Text('حساب آزمایشی ساخته شد. برای ذخیره دائمی باید سرور ایران متصل شود.')),
                    ]),
                  ),
              ],
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF49345C)),
                ),
                child: const Text(
                  'توجه: این نسخه فقط نمایشی و محلی است. شماره، کد و اطلاعات فرم به سرور ارسال یا ذخیره نمی‌شوند و کد ۱۲۳۴۵۶ واقعی یا امن نیست.',
                  style: TextStyle(color: Colors.white60, fontSize: 11, height: 1.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFFC9A4FF)),
        filled: true,
        fillColor: const Color(0xFF171220),
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF49345C)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF49345C)),
        ),
      );
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.number, required this.title, required this.active});
  final String number;
  final String title;
  final bool active;

  @override
  Widget build(BuildContext context) => Row(children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: active ? const Color(0xFF9B5CFF) : const Color(0xFF382451),
          child: Text(number, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 9),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      ]);
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF9B5CFF),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      );
}
