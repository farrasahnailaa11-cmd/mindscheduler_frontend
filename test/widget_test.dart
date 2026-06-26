import 'package:flutter_test/flutter_test.dart';
import 'package:mindscheduler_v2/main.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const MindSchedulerApp());
    expect(find.byType(MindSchedulerApp), findsOneWidget);
  });
}
