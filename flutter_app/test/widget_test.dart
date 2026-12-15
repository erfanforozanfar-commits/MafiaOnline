import 'package:flutter_test/flutter_test.dart';
import 'package:mafia_online/main.dart';

void main() {
  testWidgets('Mafia Online home screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MafiaOnlineApp());
    expect(find.text('مافیا آنلاین'), findsWidgets);
  });
}
