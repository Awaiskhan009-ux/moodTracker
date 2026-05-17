import 'package:flutter_test/flutter_test.dart';
import 'package:mood_tracker/app.dart';

void main() {
  testWidgets('App smoke test — renders without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MoodTrackerApp());
    expect(find.text('tracker'), findsOneWidget);
  });
}
