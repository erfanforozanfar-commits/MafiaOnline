import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('پروفایل')),
        body: const Center(child: Text('پروفایل، آمار بازی و تنظیمات در مرحله بعد اضافه می‌شوند.')),
      );
}
