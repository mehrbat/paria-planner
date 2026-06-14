import 'package:flutter_test/flutter_test.dart';
import 'package:paria_planner/data/planner_database.dart';
import 'package:paria_planner/main.dart';

void main() {
  testWidgets('Persian dashboard opens with an in-memory database', (
    tester,
  ) async {
    final db = PlannerDatabase.memory();
    addTearDown(db.close);

    await tester.pumpWidget(PlannerApp(databaseFuture: Future.value(db)));
    await tester.pumpAndSettle();

    expect(find.text('داشبورد'), findsOneWidget);
    expect(find.text('برنامه ماهانه'), findsOneWidget);
    expect(find.text('فرم روزانه'), findsOneWidget);
  });
}
