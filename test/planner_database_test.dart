import 'package:flutter_test/flutter_test.dart';
import 'package:paria_planner/data/planner_config.dart';
import 'package:paria_planner/data/planner_database.dart';

void main() {
  test('normalizes Persian and Arabic decimal input', () {
    expect(normalizeDecimalInput('۱۲۳٫۴۵'), '123.45');
    expect(normalizeDecimalInput('١٢٣٫٤٥'), '123.45');
    expect(normalizeDecimalInput('1,234.50'), '1234.50');
  });

  test('creates schema, seeds habits, and stores configured records', () {
    final db = PlannerDatabase.memory();
    addTearDown(db.close);

    expect(db.getHabits(), hasLength(7));

    final month = db.ensureMonth('2026-06');
    final config = tableConfig('monthlyShopping');
    db.insertRecord(
      config,
      {'item': 'دفتر', 'budget': '۱۲۳٫۴۵', 'purchase_date': '2026-06-14'},
      context: {'month_id': month['id']},
    );

    final rows = db.selectRows(config, context: {'month_id': month['id']});
    expect(rows, hasLength(1));
    expect(rows.single['item'], 'دفتر');
    expect(rows.single['budget'], 123.45);
  });

  test('uses one reusable daily record per calendar day', () {
    final db = PlannerDatabase.memory();
    addTearDown(db.close);

    final first = db.ensureDay('2026-06-14');
    final second = db.ensureDay('2026-06-14');

    expect(first['id'], second['id']);
    db.saveDailySchedule(first['id'] as int, {5: 'مطالعه'});

    final schedule = db.getDailySchedule(first['id'] as int);
    expect(schedule.firstWhere((row) => row['hour'] == 5)['plan'], 'مطالعه');
  });
}
