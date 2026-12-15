import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

/// Interactive local room prototype. Server synchronization is a later step.
class MafiaRoomGame extends FlameGame {
  final Set<int> occupiedSeats = <int>{};
  String phase = 'اتاق انتظار';
  static const int seatCount = 20;

  @override
  Color backgroundColor() => const Color(0xFF09070E);

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x;
    final h = size.y;
    if (w <= 0 || h <= 0) return;

    final bounds = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF191020), Color(0xFF08070D)],
        ).createShader(bounds),
    );

    final center = Offset(w / 2, h * .47);
    final tableW = math.min(w * .47, 210.0);
    final tableH = math.min(h * .17, 100.0);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: tableW + 34, height: tableH + 34),
      Paint()
        ..color = const Color(0xFF9B64C6).withValues(alpha: .10)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    final tableRect =
        Rect.fromCenter(center: center, width: tableW, height: tableH);
    canvas.drawOval(
      tableRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF3A2944), Color(0xFF17111F)],
        ).createShader(tableRect),
    );
    canvas.drawOval(
      tableRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFB88A56).withValues(alpha: .75),
    );
    _drawText(canvas, phase, Offset(center.dx, center.dy - 9),
        fontSize: 15, color: const Color(0xFFFFE7C2), bold: true);
    _drawText(canvas, 'MAFIA ONLINE', Offset(center.dx, center.dy + 15),
        fontSize: 8, color: const Color(0xFFC9A4D9));

    final rx = w * .405;
    final ry = h * .315;
    for (var i = 0; i < seatCount; i++) {
      final angle = (-math.pi / 2) + (2 * math.pi * i / seatCount);
      final point = Offset(
        center.dx + math.cos(angle) * rx,
        center.dy + math.sin(angle) * ry,
      );
      final occupied = occupiedSeats.contains(i);
      final double radius =
          math.max(15.0, math.min(21.0, w * .047)).toDouble();
      canvas.drawCircle(
        point,
        radius + 3,
        Paint()..color = const Color(0xFF9B64C6).withValues(alpha: .10),
      );
      canvas.drawCircle(
        point,
        radius,
        Paint()
          ..color =
              occupied ? const Color(0xFF68428A) : const Color(0xFF211A2B),
      );
      canvas.drawCircle(
        point,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color =
              occupied ? const Color(0xFFE0BD86) : const Color(0xFF75617F),
      );
      _drawText(
        canvas,
        occupied ? '✓' : '${i + 1}',
        point,
        fontSize: occupied ? 15 : 11,
        color: occupied ? const Color(0xFFFFE6B9) : Colors.white70,
        bold: true,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String value,
    Offset center, {
    required double fontSize,
    required Color color,
    bool bold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    )..layout();
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }
}

class MafiaRoomScreen extends StatefulWidget {
  const MafiaRoomScreen({super.key});

  @override
  State<MafiaRoomScreen> createState() => _MafiaRoomScreenState();
}

class _MafiaRoomScreenState extends State<MafiaRoomScreen> {
  late final MafiaRoomGame _game;
  final TextEditingController _messageController = TextEditingController();
  final List<String> _messages = <String>[
    'به اتاق آزمایشی مافیا آنلاین خوش آمدید.',
  ];
  int? _mySeat;
  bool _gameStarted = false;

  @override
  void initState() {
    super.initState();
    _game = MafiaRoomGame();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _joinSeat() {
    if (_mySeat != null) {
      _showNotice('شما از قبل روی صندلی شماره ${_mySeat! + 1} هستید.');
      return;
    }
    if (_gameStarted) {
      _showNotice('بازی شروع شده و ورود به صندلی بسته است.');
      return;
    }
    for (var i = 0; i < MafiaRoomGame.seatCount; i++) {
      if (!_game.occupiedSeats.contains(i)) {
        setState(() {
          _mySeat = i;
          _game.occupiedSeats.add(i);
        });
        _showNotice('روی صندلی شماره ${i + 1} نشستید.');
        return;
      }
    }
    _showNotice('ظرفیت اتاق تکمیل است.');
  }

  void _startOrAdvance() {
    setState(() {
      _gameStarted = true;
      _game.phase =
          _game.phase == 'اتاق انتظار' ? 'مرحله شب' : 'مرحله روز';
    });
  }

  void _sendMessage() {
    final value = _messageController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _messages.add('شما: $value');
      _messageController.clear();
    });
  }

  void _showNotice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09070E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF100B18),
        title: const Text('اتاق مافیا آنلاین'),
        actions: const [
          Center(
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: 14),
              child: Text(
                'آزمایشی • محلی',
                style: TextStyle(fontSize: 11, color: Color(0xFFFFD18B)),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: GameWidget(game: _game)),
                  Positioned(
                    top: 10,
                    left: 12,
                    right: 12,
                    child: Row(
                      children: [
                        _infoChip('بازیکنان', '${_game.occupiedSeats.length}/20'),
                        const SizedBox(width: 8),
                        _infoChip('وضعیت', _gameStarted ? 'در حال بازی' : 'در انتظار'),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 12,
                    right: 12,
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _joinSeat,
                            icon: const Icon(Icons.event_seat_outlined),
                            label: Text(_mySeat == null
                                ? 'ورود به صندلی'
                                : 'صندلی ${_mySeat! + 1}'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _startOrAdvance,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(
                                _gameStarted ? 'مرحله بعد' : 'شروع آزمایشی'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 174,
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
              decoration: const BoxDecoration(
                color: Color(0xFF15101E),
                border: Border(top: BorderSide(color: Color(0xFF443052))),
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.forum_outlined,
                          size: 17, color: Color(0xFFD4B1F4)),
                      SizedBox(width: 7),
                      Text('گفت‌وگوی اتاق',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Spacer(),
                      Text('محلی؛ هنوز آنلاین نیست',
                          style:
                              TextStyle(fontSize: 10, color: Colors.white54)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Expanded(
                    child: ListView.builder(
                      reverse: true,
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message =
                            _messages[_messages.length - 1 - index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(message,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.white70)),
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: 'پیام بنویسید...',
                            isDense: true,
                            filled: true,
                            fillColor: const Color(0xFF21192C),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _sendMessage,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xE91A1324),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF604477)),
      ),
      child: Text('$label: $value',
          style: const TextStyle(fontSize: 11, color: Colors.white)),
    );
  }
}
