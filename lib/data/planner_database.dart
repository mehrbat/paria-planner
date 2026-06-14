import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'planner_config.dart';

typedef PlannerRow = Map<String, Object?>;

class Habit {
  const Habit({required this.id, required this.title, required this.topic});

  final int id;
  final String title;
  final String topic;
}

class HabitCheck {
  const HabitCheck({required this.habit, required this.done});

  final Habit habit;
  final bool done;
}

class HabitGridHabit {
  const HabitGridHabit({
    required this.id,
    required this.title,
    required this.topic,
    required this.checks,
  });

  final int id;
  final String title;
  final String topic;
  final Map<String, bool> checks;
}

class HabitGrid {
  const HabitGrid({
    required this.monthKey,
    required this.days,
    required this.habits,
  });

  final String monthKey;
  final List<String> days;
  final List<HabitGridHabit> habits;
}

class DashboardStats {
  const DashboardStats({
    required this.monthlyTasks,
    required this.weeklyPriorities,
    required this.dailyTasks,
    required this.goals,
    required this.debts,
    required this.habits,
  });

  final int monthlyTasks;
  final int weeklyPriorities;
  final int dailyTasks;
  final int goals;
  final int debts;
  final int habits;
}

class PlannerDatabase {
  PlannerDatabase._(this._database, {this.path});

  final Database _database;
  final String? path;

  static Future<PlannerDatabase> open() async {
    final directory = await getApplicationDocumentsDirectory();
    final databasePath = p.join(directory.path, 'paria_planner.sqlite');
    await Directory(p.dirname(databasePath)).create(recursive: true);
    return openAt(databasePath);
  }

  static PlannerDatabase openAt(String databasePath) {
    final database = sqlite3.open(databasePath);
    final planner = PlannerDatabase._(database, path: databasePath);
    planner._initialize();
    return planner;
  }

  static PlannerDatabase memory() {
    final planner = PlannerDatabase._(sqlite3.openInMemory());
    planner._initialize();
    return planner;
  }

  void close() => _database.close();

  void _initialize() {
    _database.execute('PRAGMA foreign_keys = ON');
    _database.execute(schemaSql);
    _seedHabits();
  }

  PlannerRow ensureMonth(String monthKey) {
    final safeMonthKey = monthKey.trim().isEmpty
        ? todayMonthKey()
        : monthKey.trim();
    _database.execute(
      'INSERT INTO months (month_key) VALUES (?) ON CONFLICT(month_key) DO NOTHING',
      [safeMonthKey],
    );
    return _singleRow('SELECT * FROM months WHERE month_key = ?', [
      safeMonthKey,
    ]);
  }

  PlannerRow ensureWeek(String monthKey, int weekNumber) {
    final safeWeek = weekNumber.clamp(1, 4);
    final month = ensureMonth(monthKey);
    final monthId = month['id'] as int;
    _database.execute(
      '''
      INSERT INTO weeks (month_id, week_number)
      VALUES (?, ?)
      ON CONFLICT(month_id, week_number) DO NOTHING
      ''',
      [monthId, safeWeek],
    );
    final week = _singleRow(
      'SELECT * FROM weeks WHERE month_id = ? AND week_number = ?',
      [monthId, safeWeek],
    );
    return {...week, 'month_key': month['month_key']};
  }

  PlannerRow ensureDay(String dateKey) {
    final safeDateKey = dateKey.trim().isEmpty
        ? todayDateKey()
        : dateKey.trim();
    final weekday = persianWeekday(safeDateKey);
    _database.execute(
      '''
      INSERT INTO days (date_key, weekday)
      VALUES (?, ?)
      ON CONFLICT(date_key) DO NOTHING
      ''',
      [safeDateKey, weekday],
    );
    return _singleRow('SELECT * FROM days WHERE date_key = ?', [safeDateKey]);
  }

  List<PlannerRow> selectRows(
    TableConfig config, {
    Map<String, Object?> context = const {},
  }) {
    _assertKnownConfig(config);
    final clauses = <String>[];
    final params = <Object?>[];
    for (final field in config.contextFields) {
      if (context.containsKey(field)) {
        clauses.add('$field = ?');
        params.add(context[field]);
      }
    }
    final whereSql = clauses.isEmpty ? '' : ' WHERE ${clauses.join(' AND ')}';
    return _rows(
      'SELECT * FROM ${config.table}$whereSql ORDER BY ${config.orderBy}',
      params,
    );
  }

  void insertRecord(
    TableConfig config,
    Map<String, Object?> values, {
    Map<String, Object?> context = const {},
  }) {
    _assertKnownConfig(config);
    final columns = [
      ...config.contextFields,
      ...config.fields.map((field) => field.name),
    ];
    final params = <Object?>[];
    for (final column in columns) {
      final field = config.fields
          .where((candidate) => candidate.name == column)
          .firstOrNull;
      final value = field == null
          ? context[column]
          : parseFieldValue(field, values[field.name]);
      params.add(value);
    }
    final placeholders = List.filled(columns.length, '?').join(', ');
    _database.execute(
      'INSERT INTO ${config.table} (${columns.join(', ')}) VALUES ($placeholders)',
      params,
    );
  }

  void updateRecord(TableConfig config, int id, Map<String, Object?> values) {
    _assertKnownConfig(config);
    final assignments = config.fields
        .map((field) => '${field.name} = ?')
        .join(', ');
    final params = [
      ...config.fields.map(
        (field) => parseFieldValue(field, values[field.name]),
      ),
      id,
    ];
    _database.execute(
      'UPDATE ${config.table} SET $assignments WHERE id = ?',
      params,
    );
  }

  void deleteRecord(TableConfig config, int id) {
    _assertKnownConfig(config);
    _database.execute('DELETE FROM ${config.table} WHERE id = ?', [id]);
  }

  List<PlannerRow> getDailySchedule(int dayId) {
    final savedRows = _rows(
      'SELECT hour, plan FROM daily_schedule WHERE day_id = ?',
      [dayId],
    );
    final saved = {
      for (final row in savedRows)
        row['hour'] as int: (row['plan'] ?? '').toString(),
    };

    return List.generate(20, (index) {
      final hour = index + 5;
      return {'hour': hour, 'plan': saved[hour] ?? ''};
    });
  }

  void saveDailySchedule(int dayId, Map<int, String> plans) {
    final statement = _database.prepare('''
      INSERT INTO daily_schedule (day_id, hour, plan)
      VALUES (?, ?, ?)
      ON CONFLICT(day_id, hour) DO UPDATE SET plan = excluded.plan
      ''');
    try {
      for (var hour = 5; hour <= 24; hour += 1) {
        statement.execute([dayId, hour, plans[hour]?.trim() ?? '']);
      }
    } finally {
      statement.close();
    }
  }

  List<Habit> getHabits() {
    return _rows('SELECT id, title, topic FROM habits ORDER BY id').map((row) {
      return Habit(
        id: row['id'] as int,
        title: (row['title'] ?? '').toString(),
        topic: (row['topic'] ?? '').toString(),
      );
    }).toList();
  }

  void addHabit(String title, String topic) {
    final safeTitle = title.trim();
    if (safeTitle.isEmpty) {
      return;
    }
    _database.execute(
      '''
      INSERT INTO habits (title, topic)
      VALUES (?, ?)
      ON CONFLICT(title, topic) DO NOTHING
      ''',
      [safeTitle, topic.trim().isEmpty ? null : topic.trim()],
    );
  }

  void updateHabit(int id, String title, String topic) {
    final safeTitle = title.trim();
    if (safeTitle.isEmpty) {
      return;
    }
    _database.execute('UPDATE habits SET title = ?, topic = ? WHERE id = ?', [
      safeTitle,
      topic.trim().isEmpty ? null : topic.trim(),
      id,
    ]);
  }

  void deleteHabit(int id) {
    _database.execute('DELETE FROM habits WHERE id = ?', [id]);
  }

  List<HabitCheck> getDailyHabitChecks(int dayId) {
    final checks = _rows(
      'SELECT habit_id, done FROM daily_habit_checks WHERE day_id = ?',
      [dayId],
    );
    final checkedByHabit = {
      for (final row in checks)
        row['habit_id'] as int: (row['done'] as int) == 1,
    };
    return getHabits().map((habit) {
      return HabitCheck(habit: habit, done: checkedByHabit[habit.id] ?? false);
    }).toList();
  }

  void setDailyHabit(int dayId, int habitId, bool done) {
    _database.execute(
      '''
      INSERT INTO daily_habit_checks (day_id, habit_id, done)
      VALUES (?, ?, ?)
      ON CONFLICT(day_id, habit_id) DO UPDATE SET done = excluded.done
      ''',
      [dayId, habitId, done ? 1 : 0],
    );
  }

  HabitGrid getHabitMonthGrid(String monthKey) {
    final days = getMonthDays(monthKey);
    final checkedRows = _rows(
      '''
      SELECT daily_habit_checks.habit_id, days.date_key
      FROM daily_habit_checks
      INNER JOIN days ON days.id = daily_habit_checks.day_id
      WHERE daily_habit_checks.done = 1
      AND days.date_key BETWEEN ? AND ?
      ''',
      [days.first, days.last],
    );
    final checked = checkedRows
        .map((row) => '${row['habit_id']}:${row['date_key']}')
        .toSet();
    final habits = getHabits().map((habit) {
      return HabitGridHabit(
        id: habit.id,
        title: habit.title,
        topic: habit.topic,
        checks: {
          for (final day in days) day: checked.contains('${habit.id}:$day'),
        },
      );
    }).toList();
    return HabitGrid(monthKey: monthKey, days: days, habits: habits);
  }

  DashboardStats getDashboardStats() {
    final counts = {
      for (final config in allTableConfigs) config.key: _count(config.table),
    };
    return DashboardStats(
      monthlyTasks: counts['monthlyTasks'] ?? 0,
      weeklyPriorities: counts['weeklyPriorities'] ?? 0,
      dailyTasks: counts['dailyTopTasks'] ?? 0,
      goals: counts['goals'] ?? 0,
      debts: counts['debtLedger'] ?? 0,
      habits: _count('habits'),
    );
  }

  int _count(String table) {
    final result = _database.select('SELECT COUNT(*) AS value FROM $table');
    return result.first['value'] as int;
  }

  PlannerRow _singleRow(String sql, [List<Object?> params = const []]) {
    final rows = _rows(sql, params);
    if (rows.isEmpty) {
      throw StateError('No row returned for $sql');
    }
    return rows.first;
  }

  List<PlannerRow> _rows(String sql, [List<Object?> params = const []]) {
    final result = _database.select(sql, params);
    return result.map((row) {
      return {for (final column in result.columnNames) column: row[column]};
    }).toList();
  }

  void _assertKnownConfig(TableConfig config) {
    final known = tableConfigs[config.key];
    if (known == null || known.table != config.table) {
      throw ArgumentError('Unknown table config: ${config.key}');
    }
  }

  void _seedHabits() {
    for (final habit in defaultHabits) {
      _database.execute('''
        INSERT INTO habits (title, topic)
        VALUES (?, ?)
        ON CONFLICT(title, topic) DO NOTHING
        ''', habit);
    }
  }
}

Object? parseFieldValue(FieldConfig field, Object? raw) {
  if (field.type == FieldType.checkbox) {
    if (raw is bool) {
      return raw ? 1 : 0;
    }
    if (raw is num) {
      return raw == 0 ? 0 : 1;
    }
    return raw == null ? 0 : 1;
  }

  if (raw == null) {
    return null;
  }

  final value = raw.toString().trim();
  if (value.isEmpty) {
    return null;
  }

  if (field.type == FieldType.number) {
    final numeric = double.tryParse(normalizeDecimalInput(value));
    return numeric;
  }

  return value;
}

String normalizeDecimalInput(String value) {
  return value
      .replaceAllMapped(RegExp('[۰-۹]'), (match) {
        return '۰۱۲۳۴۵۶۷۸۹'.indexOf(match.group(0)!).toString();
      })
      .replaceAllMapped(RegExp('[٠-٩]'), (match) {
        return '٠١٢٣٤٥٦٧٨٩'.indexOf(match.group(0)!).toString();
      })
      .replaceAllMapped(RegExp('[٫,٬\\s]'), (match) {
        return match.group(0) == '٫' ? '.' : '';
      });
}

String todayDateKey() {
  final now = DateTime.now();
  return dateKey(now);
}

String todayMonthKey() {
  final now = DateTime.now();
  return monthKey(now);
}

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String monthKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$year-$month';
}

List<String> getMonthDays(String monthKey) {
  final parts = monthKey.split('-').map(int.tryParse).toList();
  final year = parts.isNotEmpty && parts[0] != null
      ? parts[0]!
      : DateTime.now().year;
  final month = parts.length > 1 && parts[1] != null
      ? parts[1]!
      : DateTime.now().month;
  final daysInMonth = DateTime(year, month + 1, 0).day;
  return List.generate(daysInMonth, (index) {
    final day = (index + 1).toString().padLeft(2, '0');
    return '$year-${month.toString().padLeft(2, '0')}-$day';
  });
}

String persianWeekday(String dateKey) {
  final parsed = DateTime.tryParse('$dateKey 12:00:00');
  if (parsed == null) {
    return '';
  }
  const weekdays = {
    DateTime.saturday: 'شنبه',
    DateTime.sunday: 'یکشنبه',
    DateTime.monday: 'دوشنبه',
    DateTime.tuesday: 'سه شنبه',
    DateTime.wednesday: 'چهارشنبه',
    DateTime.thursday: 'پنجشنبه',
    DateTime.friday: 'جمعه',
  };
  return weekdays[parsed.weekday] ?? '';
}

const defaultHabits = [
  ['8 لیوان آب', 'سلامتی'],
  ['ورزش', 'سلامتی'],
  ['2 ساعت مطالعه', 'تحصیلی'],
  ['درست کردن ورد', 'کاری'],
  ['ثبت هزینه ها', 'مالی'],
  ['20 دقیقه کتاب', 'رشد فردی'],
  ['کار خانه', 'خانه'],
];

const schemaSql = '''
CREATE TABLE IF NOT EXISTS months (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  month_key TEXT NOT NULL UNIQUE,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS weeks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  month_id INTEGER NOT NULL REFERENCES months(id) ON DELETE CASCADE,
  week_number INTEGER NOT NULL CHECK (week_number BETWEEN 1 AND 4),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(month_id, week_number)
);

CREATE TABLE IF NOT EXISTS days (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date_key TEXT NOT NULL UNIQUE,
  weekday TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS monthly_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  month_id INTEGER NOT NULL REFERENCES months(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  deadline TEXT,
  status TEXT
);

CREATE TABLE IF NOT EXISTS monthly_goals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  month_id INTEGER NOT NULL REFERENCES months(id) ON DELETE CASCADE,
  area TEXT,
  goal TEXT NOT NULL,
  metric TEXT
);

CREATE TABLE IF NOT EXISTS monthly_shopping_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  month_id INTEGER NOT NULL REFERENCES months(id) ON DELETE CASCADE,
  item TEXT NOT NULL,
  budget REAL,
  purchase_date TEXT
);

CREATE TABLE IF NOT EXISTS monthly_debt_summaries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  month_id INTEGER NOT NULL REFERENCES months(id) ON DELETE CASCADE,
  person TEXT NOT NULL,
  debt_i_owe REAL,
  debt_owed_to_me REAL,
  due_date TEXT,
  status TEXT
);

CREATE TABLE IF NOT EXISTS weekly_shopping_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  week_id INTEGER NOT NULL REFERENCES weeks(id) ON DELETE CASCADE,
  item TEXT NOT NULL,
  estimated_price REAL
);

CREATE TABLE IF NOT EXISTS weekly_debts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  week_id INTEGER NOT NULL REFERENCES weeks(id) ON DELETE CASCADE,
  direction TEXT,
  person TEXT NOT NULL,
  amount REAL,
  exact_date TEXT
);

CREATE TABLE IF NOT EXISTS weekly_priorities (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  week_id INTEGER NOT NULL REFERENCES weeks(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  importance TEXT
);

CREATE TABLE IF NOT EXISTS daily_schedule (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_id INTEGER NOT NULL REFERENCES days(id) ON DELETE CASCADE,
  hour INTEGER NOT NULL CHECK (hour BETWEEN 5 AND 24),
  plan TEXT,
  UNIQUE(day_id, hour)
);

CREATE TABLE IF NOT EXISTS daily_top_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_id INTEGER NOT NULL REFERENCES days(id) ON DELETE CASCADE,
  priority TEXT,
  title TEXT NOT NULL,
  estimated_time TEXT
);

CREATE TABLE IF NOT EXISTS daily_shopping_list (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_id INTEGER NOT NULL REFERENCES days(id) ON DELETE CASCADE,
  item TEXT NOT NULL,
  quantity TEXT,
  price REAL
);

CREATE TABLE IF NOT EXISTS daily_purchases (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_id INTEGER NOT NULL REFERENCES days(id) ON DELETE CASCADE,
  item TEXT NOT NULL,
  final_price REAL,
  store TEXT,
  category TEXT
);

CREATE TABLE IF NOT EXISTS daily_income (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_id INTEGER NOT NULL REFERENCES days(id) ON DELETE CASCADE,
  source TEXT NOT NULL,
  amount REAL,
  notes TEXT
);

CREATE TABLE IF NOT EXISTS daily_debts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_id INTEGER NOT NULL REFERENCES days(id) ON DELETE CASCADE,
  direction TEXT,
  person TEXT NOT NULL,
  amount REAL,
  settlement_date TEXT
);

CREATE TABLE IF NOT EXISTS habits (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  topic TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(title, topic)
);

CREATE TABLE IF NOT EXISTS daily_habit_checks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_id INTEGER NOT NULL REFERENCES days(id) ON DELETE CASCADE,
  habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
  done INTEGER NOT NULL DEFAULT 0,
  UNIQUE(day_id, habit_id)
);

CREATE TABLE IF NOT EXISTS daily_study_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_id INTEGER NOT NULL REFERENCES days(id) ON DELETE CASCADE,
  course TEXT NOT NULL,
  task TEXT NOT NULL,
  required_time TEXT,
  status TEXT
);

CREATE TABLE IF NOT EXISTS daily_work_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_id INTEGER NOT NULL REFERENCES days(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  priority TEXT,
  required_time TEXT,
  status TEXT
);

CREATE TABLE IF NOT EXISTS income_entries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT,
  source TEXT NOT NULL,
  amount REAL,
  status TEXT,
  collection_date TEXT,
  notes TEXT
);

CREATE TABLE IF NOT EXISTS future_purchases (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item TEXT NOT NULL,
  category TEXT,
  priority TEXT,
  budget REAL,
  needed_date TEXT,
  store TEXT
);

CREATE TABLE IF NOT EXISTS purchase_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  purchase_date TEXT,
  item TEXT NOT NULL,
  final_price REAL,
  store TEXT,
  category TEXT,
  has_receipt INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS debt_ledger (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  direction TEXT,
  person TEXT NOT NULL,
  amount REAL,
  loan_date TEXT,
  due_date TEXT,
  remaining_deadline TEXT,
  payment_plan TEXT,
  followed_up INTEGER NOT NULL DEFAULT 0,
  status TEXT
);

CREATE TABLE IF NOT EXISTS goals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  area TEXT,
  description TEXT NOT NULL,
  metric TEXT,
  start_date TEXT,
  end_date TEXT,
  key_actions TEXT,
  progress REAL
);

CREATE TABLE IF NOT EXISTS media_watchlist (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  type TEXT,
  genre TEXT,
  source TEXT,
  duration TEXT,
  priority TEXT,
  status TEXT
);

CREATE TABLE IF NOT EXISTS media_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  finish_date TEXT,
  type TEXT,
  title TEXT NOT NULL,
  rating REAL,
  positives TEXT,
  negatives TEXT,
  recommended_by TEXT
);

CREATE TABLE IF NOT EXISTS purchased_books (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  author TEXT,
  translator TEXT,
  publisher TEXT,
  price REAL,
  purchase_date TEXT,
  reading_status TEXT,
  current_page INTEGER
);

CREATE TABLE IF NOT EXISTS finished_books (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  start_date TEXT,
  end_date TEXT,
  rating REAL,
  personal_summary TEXT,
  key_takeaways TEXT
);

CREATE TABLE IF NOT EXISTS reading_books (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  current_page INTEGER,
  progress_percent REAL,
  finish_goal TEXT,
  daily_pages_needed INTEGER,
  notes TEXT
);

CREATE TABLE IF NOT EXISTS student_courses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  course_name TEXT NOT NULL,
  units REAL,
  instructor TEXT,
  class_time TEXT,
  source TEXT
);

CREATE TABLE IF NOT EXISTS student_assignments (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  course TEXT NOT NULL,
  title TEXT NOT NULL,
  assignment_type TEXT,
  grade REAL,
  deadline TEXT,
  status TEXT,
  progress REAL
);

CREATE TABLE IF NOT EXISTS weekly_study_plan (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_name TEXT NOT NULL,
  time_block TEXT,
  course TEXT,
  notes TEXT
);

CREATE TABLE IF NOT EXISTS student_grades (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  course TEXT NOT NULL,
  midterm REAL,
  final_exam REAL,
  practical REAL,
  final_score REAL
);

CREATE TABLE IF NOT EXISTS work_projects (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  project_name TEXT NOT NULL,
  client_team TEXT,
  deadline TEXT,
  steps TEXT,
  status_color TEXT,
  last_action TEXT
);

CREATE TABLE IF NOT EXISTS work_daily_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT,
  priority_one TEXT,
  priority_two TEXT
);

CREATE TABLE IF NOT EXISTS work_meetings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT,
  topic TEXT NOT NULL,
  decisions TEXT,
  followup_actions TEXT,
  owner TEXT,
  deadline TEXT
);

CREATE TABLE IF NOT EXISTS work_deliveries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  due_date TEXT,
  title TEXT NOT NULL,
  notes TEXT,
  status TEXT
);

CREATE TABLE IF NOT EXISTS monthly_performance (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  month_key TEXT,
  achievements TEXT,
  delays TEXT,
  new_skill TEXT,
  improvement_notes TEXT
);

CREATE INDEX IF NOT EXISTS idx_monthly_tasks_month ON monthly_tasks(month_id);
CREATE INDEX IF NOT EXISTS idx_weeks_month ON weeks(month_id);
CREATE INDEX IF NOT EXISTS idx_daily_schedule_day ON daily_schedule(day_id);
CREATE INDEX IF NOT EXISTS idx_daily_habit_day ON daily_habit_checks(day_id);
''';
