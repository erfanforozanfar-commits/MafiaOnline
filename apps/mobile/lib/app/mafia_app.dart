import 'package:flutter/material.dart';

import 'theme/mafia_theme.dart';

class MafiaOnlineApp extends StatelessWidget {
  const MafiaOnlineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مافیا آنلاین',
      debugShowCheckedModeBanner: false,
      theme: MafiaTheme.dark,
      home: const _FoundationScreen(),
    );
  }
}

class _FoundationScreen extends StatelessWidget {
  const _FoundationScreen();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sports_esports, size: 64, color: MafiaTheme.gold),
                  const SizedBox(height: 20),
                  Text(
                    'مافیا آنلاین',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'نسخه جدید در حال ساخت است',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'پایه پروژه تازه ایجاد شده؛ قابلیت‌های آنلاین هنوز فعال نیستند.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
