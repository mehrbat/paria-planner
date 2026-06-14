import { sql } from "drizzle-orm";
import { index, integer, real, sqliteTable, text, uniqueIndex } from "drizzle-orm/sqlite-core";

const id = () => integer("id").primaryKey({ autoIncrement: true });
const createdAt = () => text("created_at").notNull().default(sql`CURRENT_TIMESTAMP`);

export const months = sqliteTable("months", {
  id: id(),
  month_key: text("month_key").notNull().unique(),
  created_at: createdAt(),
});

export const weeks = sqliteTable(
  "weeks",
  {
    id: id(),
    month_id: integer("month_id")
      .notNull()
      .references(() => months.id, { onDelete: "cascade" }),
    week_number: integer("week_number").notNull(),
    created_at: createdAt(),
  },
  (table) => [uniqueIndex("weeks_month_week_unique").on(table.month_id, table.week_number), index("idx_weeks_month").on(table.month_id)],
);

export const days = sqliteTable("days", {
  id: id(),
  date_key: text("date_key").notNull().unique(),
  weekday: text("weekday"),
  created_at: createdAt(),
});

export const monthly_tasks = sqliteTable(
  "monthly_tasks",
  {
    id: id(),
    month_id: integer("month_id")
      .notNull()
      .references(() => months.id, { onDelete: "cascade" }),
    title: text("title").notNull(),
    deadline: text("deadline"),
    status: text("status"),
  },
  (table) => [index("idx_monthly_tasks_month").on(table.month_id)],
);

export const monthly_goals = sqliteTable("monthly_goals", {
  id: id(),
  month_id: integer("month_id")
    .notNull()
    .references(() => months.id, { onDelete: "cascade" }),
  area: text("area"),
  goal: text("goal").notNull(),
  metric: text("metric"),
});

export const monthly_shopping_items = sqliteTable("monthly_shopping_items", {
  id: id(),
  month_id: integer("month_id")
    .notNull()
    .references(() => months.id, { onDelete: "cascade" }),
  item: text("item").notNull(),
  budget: real("budget"),
  purchase_date: text("purchase_date"),
});

export const monthly_debt_summaries = sqliteTable("monthly_debt_summaries", {
  id: id(),
  month_id: integer("month_id")
    .notNull()
    .references(() => months.id, { onDelete: "cascade" }),
  person: text("person").notNull(),
  debt_i_owe: real("debt_i_owe"),
  debt_owed_to_me: real("debt_owed_to_me"),
  due_date: text("due_date"),
  status: text("status"),
});

export const weekly_shopping_items = sqliteTable("weekly_shopping_items", {
  id: id(),
  week_id: integer("week_id")
    .notNull()
    .references(() => weeks.id, { onDelete: "cascade" }),
  item: text("item").notNull(),
  estimated_price: real("estimated_price"),
});

export const weekly_debts = sqliteTable("weekly_debts", {
  id: id(),
  week_id: integer("week_id")
    .notNull()
    .references(() => weeks.id, { onDelete: "cascade" }),
  direction: text("direction"),
  person: text("person").notNull(),
  amount: real("amount"),
  exact_date: text("exact_date"),
});

export const weekly_priorities = sqliteTable("weekly_priorities", {
  id: id(),
  week_id: integer("week_id")
    .notNull()
    .references(() => weeks.id, { onDelete: "cascade" }),
  title: text("title").notNull(),
  importance: text("importance"),
});

export const daily_schedule = sqliteTable(
  "daily_schedule",
  {
    id: id(),
    day_id: integer("day_id")
      .notNull()
      .references(() => days.id, { onDelete: "cascade" }),
    hour: integer("hour").notNull(),
    plan: text("plan"),
  },
  (table) => [uniqueIndex("daily_schedule_day_hour_unique").on(table.day_id, table.hour), index("idx_daily_schedule_day").on(table.day_id)],
);

export const daily_top_tasks = sqliteTable("daily_top_tasks", {
  id: id(),
  day_id: integer("day_id")
    .notNull()
    .references(() => days.id, { onDelete: "cascade" }),
  priority: text("priority"),
  title: text("title").notNull(),
  estimated_time: text("estimated_time"),
});

export const daily_shopping_list = sqliteTable("daily_shopping_list", {
  id: id(),
  day_id: integer("day_id")
    .notNull()
    .references(() => days.id, { onDelete: "cascade" }),
  item: text("item").notNull(),
  quantity: text("quantity"),
  price: real("price"),
});

export const daily_purchases = sqliteTable("daily_purchases", {
  id: id(),
  day_id: integer("day_id")
    .notNull()
    .references(() => days.id, { onDelete: "cascade" }),
  item: text("item").notNull(),
  final_price: real("final_price"),
  store: text("store"),
  category: text("category"),
});

export const daily_income = sqliteTable("daily_income", {
  id: id(),
  day_id: integer("day_id")
    .notNull()
    .references(() => days.id, { onDelete: "cascade" }),
  source: text("source").notNull(),
  amount: real("amount"),
  notes: text("notes"),
});

export const daily_debts = sqliteTable("daily_debts", {
  id: id(),
  day_id: integer("day_id")
    .notNull()
    .references(() => days.id, { onDelete: "cascade" }),
  direction: text("direction"),
  person: text("person").notNull(),
  amount: real("amount"),
  settlement_date: text("settlement_date"),
});

export const habits = sqliteTable(
  "habits",
  {
    id: id(),
    title: text("title").notNull(),
    topic: text("topic"),
    created_at: createdAt(),
  },
  (table) => [uniqueIndex("habits_title_topic_unique").on(table.title, table.topic)],
);

export const daily_habit_checks = sqliteTable(
  "daily_habit_checks",
  {
    id: id(),
    day_id: integer("day_id")
      .notNull()
      .references(() => days.id, { onDelete: "cascade" }),
    habit_id: integer("habit_id")
      .notNull()
      .references(() => habits.id, { onDelete: "cascade" }),
    done: integer("done", { mode: "boolean" }).notNull().default(false),
  },
  (table) => [uniqueIndex("daily_habit_day_habit_unique").on(table.day_id, table.habit_id), index("idx_daily_habit_day").on(table.day_id)],
);

export const daily_study_tasks = sqliteTable("daily_study_tasks", {
  id: id(),
  day_id: integer("day_id")
    .notNull()
    .references(() => days.id, { onDelete: "cascade" }),
  course: text("course").notNull(),
  task: text("task").notNull(),
  required_time: text("required_time"),
  status: text("status"),
});

export const daily_work_tasks = sqliteTable("daily_work_tasks", {
  id: id(),
  day_id: integer("day_id")
    .notNull()
    .references(() => days.id, { onDelete: "cascade" }),
  title: text("title").notNull(),
  priority: text("priority"),
  required_time: text("required_time"),
  status: text("status"),
});

export const income_entries = sqliteTable("income_entries", {
  id: id(),
  date: text("date"),
  source: text("source").notNull(),
  amount: real("amount"),
  status: text("status"),
  collection_date: text("collection_date"),
  notes: text("notes"),
});

export const future_purchases = sqliteTable("future_purchases", {
  id: id(),
  item: text("item").notNull(),
  category: text("category"),
  priority: text("priority"),
  budget: real("budget"),
  needed_date: text("needed_date"),
  store: text("store"),
});

export const purchase_history = sqliteTable("purchase_history", {
  id: id(),
  purchase_date: text("purchase_date"),
  item: text("item").notNull(),
  final_price: real("final_price"),
  store: text("store"),
  category: text("category"),
  has_receipt: integer("has_receipt", { mode: "boolean" }).notNull().default(false),
});

export const debt_ledger = sqliteTable("debt_ledger", {
  id: id(),
  direction: text("direction"),
  person: text("person").notNull(),
  amount: real("amount"),
  loan_date: text("loan_date"),
  due_date: text("due_date"),
  remaining_deadline: text("remaining_deadline"),
  payment_plan: text("payment_plan"),
  followed_up: integer("followed_up", { mode: "boolean" }).notNull().default(false),
  status: text("status"),
});

export const goals = sqliteTable("goals", {
  id: id(),
  area: text("area"),
  description: text("description").notNull(),
  metric: text("metric"),
  start_date: text("start_date"),
  end_date: text("end_date"),
  key_actions: text("key_actions"),
  progress: real("progress"),
});

export const media_watchlist = sqliteTable("media_watchlist", {
  id: id(),
  title: text("title").notNull(),
  type: text("type"),
  genre: text("genre"),
  source: text("source"),
  duration: text("duration"),
  priority: text("priority"),
  status: text("status"),
});

export const media_history = sqliteTable("media_history", {
  id: id(),
  finish_date: text("finish_date"),
  type: text("type"),
  title: text("title").notNull(),
  rating: real("rating"),
  positives: text("positives"),
  negatives: text("negatives"),
  recommended_by: text("recommended_by"),
});

export const purchased_books = sqliteTable("purchased_books", {
  id: id(),
  title: text("title").notNull(),
  author: text("author"),
  translator: text("translator"),
  publisher: text("publisher"),
  price: real("price"),
  purchase_date: text("purchase_date"),
  reading_status: text("reading_status"),
  current_page: integer("current_page"),
});

export const finished_books = sqliteTable("finished_books", {
  id: id(),
  title: text("title").notNull(),
  start_date: text("start_date"),
  end_date: text("end_date"),
  rating: real("rating"),
  personal_summary: text("personal_summary"),
  key_takeaways: text("key_takeaways"),
});

export const reading_books = sqliteTable("reading_books", {
  id: id(),
  title: text("title").notNull(),
  current_page: integer("current_page"),
  progress_percent: real("progress_percent"),
  finish_goal: text("finish_goal"),
  daily_pages_needed: integer("daily_pages_needed"),
  notes: text("notes"),
});

export const student_courses = sqliteTable("student_courses", {
  id: id(),
  course_name: text("course_name").notNull(),
  units: real("units"),
  instructor: text("instructor"),
  class_time: text("class_time"),
  source: text("source"),
});

export const student_assignments = sqliteTable("student_assignments", {
  id: id(),
  course: text("course").notNull(),
  title: text("title").notNull(),
  assignment_type: text("assignment_type"),
  grade: real("grade"),
  deadline: text("deadline"),
  status: text("status"),
  progress: real("progress"),
});

export const weekly_study_plan = sqliteTable("weekly_study_plan", {
  id: id(),
  day_name: text("day_name").notNull(),
  time_block: text("time_block"),
  course: text("course"),
  notes: text("notes"),
});

export const student_grades = sqliteTable("student_grades", {
  id: id(),
  course: text("course").notNull(),
  midterm: real("midterm"),
  final_exam: real("final_exam"),
  practical: real("practical"),
  final_score: real("final_score"),
});

export const work_projects = sqliteTable("work_projects", {
  id: id(),
  project_name: text("project_name").notNull(),
  client_team: text("client_team"),
  deadline: text("deadline"),
  steps: text("steps"),
  status_color: text("status_color"),
  last_action: text("last_action"),
});

export const work_daily_tasks = sqliteTable("work_daily_tasks", {
  id: id(),
  date: text("date"),
  priority_one: text("priority_one"),
  priority_two: text("priority_two"),
});

export const work_meetings = sqliteTable("work_meetings", {
  id: id(),
  date: text("date"),
  topic: text("topic").notNull(),
  decisions: text("decisions"),
  followup_actions: text("followup_actions"),
  owner: text("owner"),
  deadline: text("deadline"),
});

export const work_deliveries = sqliteTable("work_deliveries", {
  id: id(),
  due_date: text("due_date"),
  title: text("title").notNull(),
  notes: text("notes"),
  status: text("status"),
});

export const monthly_performance = sqliteTable("monthly_performance", {
  id: id(),
  month_key: text("month_key"),
  achievements: text("achievements"),
  delays: text("delays"),
  new_skill: text("new_skill"),
  improvement_notes: text("improvement_notes"),
});

export const tablesByName = {
  months,
  weeks,
  days,
  monthly_tasks,
  monthly_goals,
  monthly_shopping_items,
  monthly_debt_summaries,
  weekly_shopping_items,
  weekly_debts,
  weekly_priorities,
  daily_schedule,
  daily_top_tasks,
  daily_shopping_list,
  daily_purchases,
  daily_income,
  daily_debts,
  habits,
  daily_habit_checks,
  daily_study_tasks,
  daily_work_tasks,
  income_entries,
  future_purchases,
  purchase_history,
  debt_ledger,
  goals,
  media_watchlist,
  media_history,
  purchased_books,
  finished_books,
  reading_books,
  student_courses,
  student_assignments,
  weekly_study_plan,
  student_grades,
  work_projects,
  work_daily_tasks,
  work_meetings,
  work_deliveries,
  monthly_performance,
};
