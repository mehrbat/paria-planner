import { mkdirSync } from "node:fs";
import path from "node:path";
import Database from "better-sqlite3";
import { and, count, eq, sql, type SQL } from "drizzle-orm";
import { drizzle } from "drizzle-orm/better-sqlite3";
import type { AnySQLiteTable } from "drizzle-orm/sqlite-core";
import * as schema from "@/lib/db-schema";
import { allTableConfigs, FieldConfig, TableConfig } from "@/lib/planner-schema";

export type PlannerRow = Record<string, string | number | boolean | null>;

export type Habit = {
  id: number;
  title: string;
  topic: string;
};

export type HabitGrid = {
  monthKey: string;
  days: string[];
  habits: Array<Habit & { checks: Record<string, boolean> }>;
};

const dataDir = path.join(process.cwd(), "data");
const dbPath = path.join(dataDir, "planner.sqlite");
type DrizzleDatabase = ReturnType<typeof drizzle<typeof schema>>;
type PlannerTable = AnySQLiteTable & Record<string, unknown>;

type GlobalWithDb = typeof globalThis & {
  plannerDb?: DrizzleDatabase;
  plannerSqlite?: Database.Database;
};

const globalWithDb = globalThis as GlobalWithDb;

function database(): DrizzleDatabase {
  if (!globalWithDb.plannerDb) {
    mkdirSync(dataDir, { recursive: true });
    const client = new Database(dbPath);
    client.pragma("foreign_keys = ON");
    client.exec(schemaSql);
    const db = drizzle(client, { schema });
    seedHabits(db);
    globalWithDb.plannerDb = db;
    globalWithDb.plannerSqlite = client;
  }

  return globalWithDb.plannerDb;
}

const schemaSql = `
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
`;

const defaultHabits = [
  ["8 لیوان آب", "سلامتی"],
  ["ورزش", "سلامتی"],
  ["2 ساعت مطالعه", "تحصیلی"],
  ["درست کردن ورد", "کاری"],
  ["ثبت هزینه ها", "مالی"],
  ["20 دقیقه کتاب", "رشد فردی"],
  ["کار خانه", "خانه"],
] as const;

function seedHabits(db: DrizzleDatabase) {
  for (const [title, topic] of defaultHabits) {
    db.insert(schema.habits).values({ title, topic }).onConflictDoNothing().run();
  }
}

export function getDatabasePath() {
  database();
  return dbPath;
}

export function ensureMonth(monthKey: string): PlannerRow {
  const db = database();
  db.insert(schema.months).values({ month_key: monthKey }).onConflictDoNothing().run();
  const month = db.select().from(schema.months).where(eq(schema.months.month_key, monthKey)).get();
  if (!month) {
    throw new Error("Could not create month");
  }
  return month;
}

export function ensureWeek(monthKey: string, weekNumber: number): PlannerRow {
  const db = database();
  const safeWeek = Math.min(4, Math.max(1, Number.isFinite(weekNumber) ? weekNumber : 1));
  const month = ensureMonth(monthKey);
  db.insert(schema.weeks)
    .values({ month_id: Number(month.id), week_number: safeWeek })
    .onConflictDoNothing()
    .run();
  const week = db
    .select()
    .from(schema.weeks)
    .where(and(eq(schema.weeks.month_id, Number(month.id)), eq(schema.weeks.week_number, safeWeek)))
    .get();
  if (!week) {
    throw new Error("Could not create week");
  }
  return { ...week, month_key: month.month_key };
}

export function ensureDay(dateKey: string): PlannerRow {
  const db = database();
  const weekday = new Intl.DateTimeFormat("fa-IR", { weekday: "long" }).format(new Date(`${dateKey}T12:00:00`));
  db.insert(schema.days).values({ date_key: dateKey, weekday }).onConflictDoNothing().run();
  const day = db.select().from(schema.days).where(eq(schema.days.date_key, dateKey)).get();
  if (!day) {
    throw new Error("Could not create day");
  }
  return day;
}

export function selectRows(config: TableConfig, context: Record<string, string | number> = {}): PlannerRow[] {
  const db = database();
  const table = tableForConfig(config);
  const allowedContext = config.contextFields ?? [];
  const clauses = [];

  for (const field of allowedContext) {
    const column = table[field];
    if (context[field] !== undefined && isColumn(column)) {
      clauses.push(eq(column, context[field]));
    }
  }

  const query = db
    .select()
    .from(table)
    .$dynamic()
    .where(clauses.length ? and(...clauses) : undefined)
    .orderBy(sql.raw(config.orderBy ?? "id DESC"));

  return query.all() as PlannerRow[];
}

export function insertConfiguredRecord(config: TableConfig, formData: FormData) {
  const db = database();
  const table = tableForConfig(config);
  const columns = [...(config.contextFields ?? []), ...config.fields.map((field) => field.name)];
  const values = Object.fromEntries(columns.map((column) => {
    const field = config.fields.find((candidate) => candidate.name === column);
    return [column, field ? parseFieldValue(field, formData) : parseContextValue(formData.get(column))];
  }));

  db.insert(table).values(values).run();
}

export function updateConfiguredRecord(config: TableConfig, id: number, formData: FormData) {
  const db = database();
  const table = tableForConfig(config);
  const values = Object.fromEntries(config.fields.map((field) => [field.name, parseFieldValue(field, formData)]));
  const idColumn = table.id;
  if (!isColumn(idColumn)) {
    throw new Error(`Missing id column for ${config.table}`);
  }
  db.update(table).set(values).where(eq(idColumn, id)).run();
}

export function deleteConfiguredRecord(config: TableConfig, id: number) {
  const table = tableForConfig(config);
  const idColumn = table.id;
  if (!isColumn(idColumn)) {
    throw new Error(`Missing id column for ${config.table}`);
  }
  database().delete(table).where(eq(idColumn, id)).run();
}

function tableForConfig(config: TableConfig): PlannerTable {
  const table = schema.tablesByName[config.table as keyof typeof schema.tablesByName];
  if (!table) {
    throw new Error(`Unknown database table: ${config.table}`);
  }
  return table as unknown as PlannerTable;
}

// Generic form rendering addresses columns by the fixed PDF field names.
function isColumn(value: unknown): value is any {
  return value !== undefined && value !== null;
}

function parseContextValue(value: FormDataEntryValue | null): string | number | null {
  if (value === null) {
    return null;
  }
  const text = String(value);
  if (/^\d+$/.test(text)) {
    return Number(text);
  }
  return text || null;
}

function parseFieldValue(field: FieldConfig, formData: FormData): string | number | boolean | null {
  if (field.type === "checkbox") {
    return formData.get(field.name) ? true : false;
  }

  const raw = formData.get(field.name);
  if (raw === null) {
    return null;
  }

  const value = String(raw).trim();
  if (!value) {
    return null;
  }

  if (field.type === "number") {
    const numeric = Number(normalizeDecimalInput(value));
    return Number.isFinite(numeric) ? numeric : null;
  }

  return value;
}

function normalizeDecimalInput(value: string) {
  return value
    .replace(/[۰-۹]/g, (digit) => String("۰۱۲۳۴۵۶۷۸۹".indexOf(digit)))
    .replace(/[٠-٩]/g, (digit) => String("٠١٢٣٤٥٦٧٨٩".indexOf(digit)))
    .replace(/[٫,٬\s]/g, (match) => (match === "٫" ? "." : ""));
}

export function getDailySchedule(dayId: number) {
  const savedRows = database()
    .select({ hour: schema.daily_schedule.hour, plan: schema.daily_schedule.plan })
    .from(schema.daily_schedule)
    .where(eq(schema.daily_schedule.day_id, dayId))
    .all();
  const saved = new Map(savedRows.map((entry) => [Number(entry.hour), String(entry.plan ?? "")]));

  return Array.from({ length: 20 }, (_, index) => {
    const hour = index + 5;
    return {
      hour,
      plan: saved.get(hour) ?? "",
    };
  });
}

export function saveDailySchedule(dayId: number, formData: FormData) {
  const db = database();
  for (let hour = 5; hour <= 24; hour += 1) {
    const plan = String(formData.get(`hour_${hour}`) ?? "").trim();
    db.insert(schema.daily_schedule)
      .values({ day_id: dayId, hour, plan })
      .onConflictDoUpdate({
        target: [schema.daily_schedule.day_id, schema.daily_schedule.hour],
        set: { plan },
      })
      .run();
  }
}

export function getHabits(): Habit[] {
  return database()
    .select({ id: schema.habits.id, title: schema.habits.title, topic: schema.habits.topic })
    .from(schema.habits)
    .orderBy(schema.habits.id)
    .all()
    .map((habit) => ({ ...habit, topic: habit.topic ?? "" }));
}

export function addHabit(title: string, topic: string) {
  if (!title.trim()) {
    return;
  }
  database().insert(schema.habits).values({ title: title.trim(), topic: topic.trim() || null }).onConflictDoNothing().run();
}

export function deleteHabit(id: number) {
  database().delete(schema.habits).where(eq(schema.habits.id, id)).run();
}

export function updateHabit(id: number, title: string, topic: string) {
  if (!title.trim()) {
    return;
  }
  database()
    .update(schema.habits)
    .set({ title: title.trim(), topic: topic.trim() || null })
    .where(eq(schema.habits.id, id))
    .run();
}

export function getDailyHabitChecks(dayId: number) {
  const habits = getHabits();
  const checkedRows = database()
    .select({ habit_id: schema.daily_habit_checks.habit_id, done: schema.daily_habit_checks.done })
    .from(schema.daily_habit_checks)
    .where(eq(schema.daily_habit_checks.day_id, dayId))
    .all();
  const checked = new Map(checkedRows.map((entry) => [Number(entry.habit_id), Boolean(entry.done)]));
  return habits.map((habit) => ({
    ...habit,
    done: checked.get(habit.id) ?? false,
  }));
}

export function setDailyHabit(dayId: number, habitId: number, done: boolean) {
  database()
    .insert(schema.daily_habit_checks)
    .values({ day_id: dayId, habit_id: habitId, done })
    .onConflictDoUpdate({
      target: [schema.daily_habit_checks.day_id, schema.daily_habit_checks.habit_id],
      set: { done },
    })
    .run();
}

export function getHabitMonthGrid(monthKey: string): HabitGrid {
  const habits = getHabits();
  const days = getMonthDays(monthKey);
  const db = database();
  const start = days[0];
  const end = days[days.length - 1];
  const checkedRows = db
    .select({ habit_id: schema.habits.id, date_key: schema.days.date_key })
    .from(schema.daily_habit_checks)
    .innerJoin(schema.habits, eq(schema.habits.id, schema.daily_habit_checks.habit_id))
    .innerJoin(schema.days, eq(schema.days.id, schema.daily_habit_checks.day_id))
    .where(
      and(
        eq(schema.daily_habit_checks.done, true),
        sql`${schema.days.date_key} BETWEEN ${start} AND ${end}`,
      ),
    )
    .all();
  const checked = new Set(checkedRows.map((entry) => `${entry.habit_id}:${entry.date_key}`));

  return {
    monthKey,
    days,
    habits: habits.map((habit) => ({
      ...habit,
      checks: Object.fromEntries(days.map((day) => [day, checked.has(`${habit.id}:${day}`)])),
    })),
  };
}

function getMonthDays(monthKey: string) {
  const [year, month] = monthKey.split("-").map(Number);
  const daysInMonth = new Date(year, month, 0).getDate();
  return Array.from({ length: daysInMonth }, (_, index) => {
    const day = String(index + 1).padStart(2, "0");
    return `${monthKey}-${day}`;
  });
}

export function getDashboardStats() {
  const db = database();
  const counts = Object.fromEntries(
    allTableConfigs.map((config) => {
      const table = tableForConfig(config);
      const result = db.select({ value: count() }).from(table).get();
      return [config.key, Number(result?.value ?? 0)];
    }),
  );

  const habitCount = db.select({ value: count() }).from(schema.habits).get();
  return {
    monthlyTasks: counts.monthlyTasks ?? 0,
    weeklyPriorities: counts.weeklyPriorities ?? 0,
    dailyTasks: counts.dailyTopTasks ?? 0,
    goals: counts.goals ?? 0,
    debts: counts.debtLedger ?? 0,
    habits: Number(habitCount?.value ?? 0),
  };
}
