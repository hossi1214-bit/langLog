import 'package:flutter_test/flutter_test.dart';
import 'package:lang_log/diary_service.dart';
import 'package:lang_log/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the core daily writing experience', (tester) async {
    await tester.pumpWidget(LangLogApp(store: DiaryStore()));
    await tester.pumpAndSettle();
    expect(find.text('今日は、1文だけでいい。'), findsOneWidget);
    expect(find.text('今日の一文'), findsOneWidget);
    expect(find.text('今日のお題'), findsOneWidget);
  });

  testWidgets('requires a sentence before review', (tester) async {
    await tester.pumpWidget(LangLogApp(store: DiaryStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('今日の一文'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AIに見てもらう'));
    await tester.pump();
    expect(find.text('まずは1文書いてみましょう。'), findsOneWidget);
  });
}
