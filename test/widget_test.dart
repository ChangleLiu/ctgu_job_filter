import 'package:flutter_test/flutter_test.dart';
import 'package:ctgu_job_filter/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const JobFilterApp());
    expect(find.text('三峡大学就业信息筛选'), findsOneWidget);
  });
}
