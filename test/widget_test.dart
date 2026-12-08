
import 'package:flutter_test/flutter_test.dart';
import 'package:tugasp12_pitstop/main.dart';

void main() {
  testWidgets('Aplikasi PitStop berhasil dibuka',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PitStopApp());

    expect(find.text('Profile PitStop'), findsNothing);
    expect(find.text('Form Data Sparepart'), findsOneWidget);
  });
}