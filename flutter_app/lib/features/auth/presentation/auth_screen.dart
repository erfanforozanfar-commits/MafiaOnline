import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _isRegister = false;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _busy = false;
  String? _message;
  bool _isError = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _setMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _message = message;
      _isError = isError;
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    if (!AppConfig.hasSupabase) {
      _setMessage(
        'اتصال سرور هنوز تنظیم نشده است. ابتدا آدرس پروژه و کلید عمومی Supabase را در تنظیمات ساخت وارد کن.',
        isError: true,
      );
      return;
    }

    setState(() {
      _busy = true;
      _message = null;
    });

    try {
      final auth = Supabase.instance.client.auth;
      if (_isRegister) {
        final response = await auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (!mounted) return;
        if (response.session == null) {
          _setMessage('حساب ساخته شد. برای فعال‌سازی، ایمیل تأیید را بررسی کن.');
        } else {
          context.go('/');
        }
      } else {
        await auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (mounted) context.go('/');
      }
    } on AuthException catch (error) {
      _setMessage(error.message, isError: true);
    } catch (_) {
      _setMessage('ارتباط با سرور برقرار نشد. اینترنت و تنظیمات را بررسی کن.', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      _setMessage('ابتدا ایمیل معتبر خود را وارد کن.', isError: true);
      return;
    }
    if (!AppConfig.hasSupabase) {
      _setMessage('اتصال Supabase هنوز پیکربندی نشده است.', isError: true);
      return;
    }

    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      _setMessage('اگر این ایمیل در سامانه ثبت شده باشد، پیام بازیابی برای آن ارسال می‌شود.');
    } on AuthException catch (error) {
      _setMessage(error.message, isError: true);
    } catch (_) {
      _setMessage('ارسال درخواست انجام نشد. دوباره تلاش کن.', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _decoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppTheme.muted),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppTheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF343744)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF343744)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppTheme.accent, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isRegister ? 'ساخت حساب کاربری' : 'خوش برگشتی';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: IconButton(
                        tooltip: 'بازگشت',
                        onPressed: _busy ? null : () => context.go('/'),
                        icon: const Icon(Icons.arrow_forward_rounded),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 82,
                      height: 82,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceAlt,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: AppTheme.accent.withValues(alpha: .55)),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accent.withValues(alpha: .10),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.theater_comedy_rounded, size: 43, color: AppTheme.accent),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'MAFIA ONLINE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.accent,
                        letterSpacing: 3,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRegister
                          ? 'برای ورود به شهر، حساب خودت را بساز.'
                          : 'برای ادامه بازی وارد حساب خودت شو.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.muted, fontSize: 13, height: 1.8),
                    ),
                    const SizedBox(height: 30),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      autofillHints: const [AutofillHints.email],
                      decoration: _decoration(label: 'ایمیل', icon: Icons.email_outlined),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                          return 'یک ایمیل معتبر وارد کن.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _password,
                      obscureText: !_passwordVisible,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      autofillHints: _isRegister
                          ? const [AutofillHints.newPassword]
                          : const [AutofillHints.password],
                      decoration: _decoration(
                        label: 'رمز عبور',
                        icon: Icons.lock_outline_rounded,
                        suffixIcon: IconButton(
                          tooltip: _passwordVisible ? 'پنهان کردن رمز' : 'نمایش رمز',
                          onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                          icon: Icon(_passwordVisible ? Icons.visibility_off : Icons.visibility),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 8) {
                          return 'رمز عبور باید حداقل ۸ نویسه باشد.';
                        }
                        return null;
                      },
                    ),
                    if (_isRegister) ...[
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: _confirmPassword,
                        obscureText: !_confirmPasswordVisible,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        decoration: _decoration(
                          label: 'تکرار رمز عبور',
                          icon: Icons.lock_reset_rounded,
                          suffixIcon: IconButton(
                            tooltip: _confirmPasswordVisible ? 'پنهان کردن رمز' : 'نمایش رمز',
                            onPressed: () => setState(() => _confirmPasswordVisible = !_confirmPasswordVisible),
                            icon: Icon(_confirmPasswordVisible ? Icons.visibility_off : Icons.visibility),
                          ),
                        ),
                        validator: (value) {
                          if (value != _password.text) return 'رمزهای عبور یکسان نیستند.';
                          return null;
                        },
                      ),
                    ],
                    if (!_isRegister)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: _busy ? null : _resetPassword,
                          child: const Text('رمز عبور را فراموش کرده‌ام'),
                        ),
                      ),
                    if (_message != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: _isError
                              ? const Color(0xFF5A2929).withValues(alpha: .35)
                              : const Color(0xFF24543D).withValues(alpha: .35),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _isError ? const Color(0xFFB85C5C) : const Color(0xFF4D9B70),
                          ),
                        ),
                        child: Text(
                          _message!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, height: 1.7),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          foregroundColor: const Color(0xFF211A12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: _busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(
                                _isRegister ? 'ساخت حساب' : 'ورود به حساب',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                                _isRegister = !_isRegister;
                                _message = null;
                                _formKey.currentState?.reset();
                              }),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        side: const BorderSide(color: Color(0xFF45434A)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        _isRegister ? 'حساب دارم؛ ورود' : 'حساب ندارم؛ ثبت‌نام',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'با ادامه، از اطلاعات حساب خود محافظت کن و رمز عبورت را با دیگران به اشتراک نگذار.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.muted, fontSize: 10, height: 1.7),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
