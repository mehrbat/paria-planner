export type FieldType =
  | "text"
  | "textarea"
  | "date"
  | "month"
  | "number"
  | "select"
  | "checkbox";

export type FieldConfig = {
  name: string;
  label: string;
  type: FieldType;
  required?: boolean;
  placeholder?: string;
  options?: string[];
};

export type TableConfig = {
  key: string;
  table: string;
  title: string;
  description?: string;
  fields: FieldConfig[];
  contextFields?: string[];
  orderBy?: string;
};

export type CollectionSection = {
  slug: string;
  title: string;
  description: string;
  tableKeys: string[];
};

const statusOptions = ["در انتظار", "در حال انجام", "انجام شد", "لغو شد"];
const priorityOptions = ["1", "2", "3", "کم", "متوسط", "زیاد"];
const studyWorkAreas = ["مالی", "کاری", "تحصیلی", "شخصی"];
const debtDirections = ["من به دیگران", "دیگران به من"];
const mediaTypes = ["تماشا", "گوش دادن", "فیلم", "سریال", "پادکست", "موسیقی", "دوره"];
const readingStatus = ["نخوانده", "در حال خواندن", "خوانده شده", "رها شده"];
const colorStatus = ["سبز", "زرد", "قرمز"];

export const tableConfigs = {
  monthlyTasks: {
    key: "monthlyTasks",
    table: "monthly_tasks",
    title: "کارهای ضروری ماه",
    fields: [
      { name: "title", label: "کار", type: "text", required: true },
      { name: "deadline", label: "ضرب الاجل", type: "date" },
      { name: "status", label: "وضعیت", type: "select", options: statusOptions },
    ],
    contextFields: ["month_id"],
    orderBy: "deadline IS NULL, deadline, id DESC",
  },
  monthlyGoals: {
    key: "monthlyGoals",
    table: "monthly_goals",
    title: "اهداف ماه",
    fields: [
      { name: "area", label: "دسته", type: "select", options: studyWorkAreas, required: true },
      { name: "goal", label: "هدف", type: "text", required: true },
      { name: "metric", label: "شاخص اندازه گیری", type: "text" },
    ],
    contextFields: ["month_id"],
    orderBy: "id DESC",
  },
  monthlyShopping: {
    key: "monthlyShopping",
    table: "monthly_shopping_items",
    title: "خرید ماهانه غیرخوراکی",
    fields: [
      { name: "item", label: "کالا", type: "text", required: true },
      { name: "budget", label: "بودجه", type: "number" },
      { name: "purchase_date", label: "تاریخ خرید", type: "date" },
    ],
    contextFields: ["month_id"],
    orderBy: "purchase_date IS NULL, purchase_date, id DESC",
  },
  monthlyDebts: {
    key: "monthlyDebts",
    table: "monthly_debt_summaries",
    title: "خلاصه بدهی های ماه",
    fields: [
      { name: "person", label: "شخص", type: "text", required: true },
      { name: "debt_i_owe", label: "بدهی من به او", type: "number" },
      { name: "debt_owed_to_me", label: "بدهی او به من", type: "number" },
      { name: "due_date", label: "سررسید", type: "date" },
      { name: "status", label: "وضعیت", type: "select", options: statusOptions },
    ],
    contextFields: ["month_id"],
    orderBy: "due_date IS NULL, due_date, id DESC",
  },
  weeklyShopping: {
    key: "weeklyShopping",
    table: "weekly_shopping_items",
    title: "لیست خرید هفته",
    fields: [
      { name: "item", label: "کالا", type: "text", required: true },
      { name: "estimated_price", label: "قیمت تخمینی", type: "number" },
    ],
    contextFields: ["week_id"],
    orderBy: "id DESC",
  },
  weeklyDebts: {
    key: "weeklyDebts",
    table: "weekly_debts",
    title: "بدهی هفته",
    fields: [
      { name: "direction", label: "نوع", type: "select", options: debtDirections, required: true },
      { name: "person", label: "شخص", type: "text", required: true },
      { name: "amount", label: "مبلغ", type: "number" },
      { name: "exact_date", label: "تاریخ دقیق", type: "date" },
    ],
    contextFields: ["week_id"],
    orderBy: "exact_date IS NULL, exact_date, id DESC",
  },
  weeklyPriorities: {
    key: "weeklyPriorities",
    table: "weekly_priorities",
    title: "اولویت های درسی / کاری",
    fields: [
      { name: "title", label: "اولویت", type: "text", required: true },
      { name: "importance", label: "درجه اهمیت", type: "select", options: priorityOptions },
    ],
    contextFields: ["week_id"],
    orderBy: "id DESC",
  },
  dailyTopTasks: {
    key: "dailyTopTasks",
    table: "daily_top_tasks",
    title: "سه وظیفه اصلی امروز",
    fields: [
      { name: "priority", label: "اولویت", type: "select", options: ["1", "2", "3"], required: true },
      { name: "title", label: "کار", type: "text", required: true },
      { name: "estimated_time", label: "زمان تخمینی", type: "text" },
    ],
    contextFields: ["day_id"],
    orderBy: "CAST(priority AS INTEGER), id DESC",
  },
  dailyShoppingList: {
    key: "dailyShoppingList",
    table: "daily_shopping_list",
    title: "لیست خرید امروز",
    fields: [
      { name: "item", label: "کالا", type: "text", required: true },
      { name: "quantity", label: "مقدار", type: "text" },
      { name: "price", label: "قیمت", type: "number" },
    ],
    contextFields: ["day_id"],
    orderBy: "id DESC",
  },
  dailyPurchases: {
    key: "dailyPurchases",
    table: "daily_purchases",
    title: "خرید شده های امروز",
    fields: [
      { name: "item", label: "کالا", type: "text", required: true },
      { name: "final_price", label: "قیمت نهایی", type: "number" },
      { name: "store", label: "محل خرید", type: "text" },
      { name: "category", label: "دسته بندی", type: "text" },
    ],
    contextFields: ["day_id"],
    orderBy: "id DESC",
  },
  dailyIncome: {
    key: "dailyIncome",
    table: "daily_income",
    title: "درآمد امروز",
    fields: [
      { name: "source", label: "منبع", type: "text", required: true },
      { name: "amount", label: "مبلغ", type: "number" },
      { name: "notes", label: "توضیحات", type: "textarea" },
    ],
    contextFields: ["day_id"],
    orderBy: "id DESC",
  },
  dailyDebts: {
    key: "dailyDebts",
    table: "daily_debts",
    title: "بدهی امروز",
    fields: [
      { name: "direction", label: "نوع", type: "select", options: debtDirections, required: true },
      { name: "person", label: "شخص", type: "text", required: true },
      { name: "amount", label: "مبلغ", type: "number" },
      { name: "settlement_date", label: "تاریخ تسویه", type: "date" },
    ],
    contextFields: ["day_id"],
    orderBy: "settlement_date IS NULL, settlement_date, id DESC",
  },
  dailyStudyTasks: {
    key: "dailyStudyTasks",
    table: "daily_study_tasks",
    title: "وظایف درسی امروز",
    fields: [
      { name: "course", label: "درس", type: "text", required: true },
      { name: "task", label: "مبحث / تکلیف", type: "text", required: true },
      { name: "required_time", label: "زمان لازم", type: "text" },
      { name: "status", label: "وضعیت", type: "select", options: statusOptions },
    ],
    contextFields: ["day_id"],
    orderBy: "id DESC",
  },
  dailyWorkTasks: {
    key: "dailyWorkTasks",
    table: "daily_work_tasks",
    title: "وظایف کاری روز",
    fields: [
      { name: "title", label: "کار", type: "text", required: true },
      { name: "priority", label: "اولویت", type: "select", options: ["1", "2", "3"] },
      { name: "required_time", label: "زمان لازم", type: "text" },
      { name: "status", label: "وضعیت", type: "select", options: statusOptions },
    ],
    contextFields: ["day_id"],
    orderBy: "CAST(priority AS INTEGER), id DESC",
  },
  incomeEntries: {
    key: "incomeEntries",
    table: "income_entries",
    title: "درآمدها",
    fields: [
      { name: "date", label: "تاریخ", type: "date" },
      { name: "source", label: "منبع درآمد", type: "text", required: true },
      { name: "amount", label: "مبلغ", type: "number" },
      { name: "status", label: "وضعیت", type: "select", options: statusOptions },
      { name: "collection_date", label: "تاریخ وصول", type: "date" },
      { name: "notes", label: "توضیحات", type: "textarea" },
    ],
    orderBy: "date IS NULL, date DESC, id DESC",
  },
  futurePurchases: {
    key: "futurePurchases",
    table: "future_purchases",
    title: "لیست خرید آتی",
    fields: [
      { name: "item", label: "کالا", type: "text", required: true },
      { name: "category", label: "دسته بندی", type: "text" },
      { name: "priority", label: "اولویت", type: "select", options: priorityOptions },
      { name: "budget", label: "بودجه", type: "number" },
      { name: "needed_date", label: "تاریخ نیاز", type: "date" },
      { name: "store", label: "فروشگاه", type: "text" },
    ],
    orderBy: "needed_date IS NULL, needed_date, id DESC",
  },
  purchaseHistory: {
    key: "purchaseHistory",
    table: "purchase_history",
    title: "خرید شده ها",
    fields: [
      { name: "purchase_date", label: "تاریخ خرید", type: "date" },
      { name: "item", label: "کالا", type: "text", required: true },
      { name: "final_price", label: "قیمت نهایی", type: "number" },
      { name: "store", label: "محل خرید", type: "text" },
      { name: "category", label: "دسته بندی", type: "text" },
      { name: "has_receipt", label: "رسید؟", type: "checkbox" },
    ],
    orderBy: "purchase_date IS NULL, purchase_date DESC, id DESC",
  },
  debtLedger: {
    key: "debtLedger",
    table: "debt_ledger",
    title: "بدهی ها",
    fields: [
      { name: "direction", label: "نوع", type: "select", options: debtDirections, required: true },
      { name: "person", label: "شخص", type: "text", required: true },
      { name: "amount", label: "مبلغ", type: "number" },
      { name: "loan_date", label: "تاریخ قرض", type: "date" },
      { name: "due_date", label: "تاریخ سررسید", type: "date" },
      { name: "remaining_deadline", label: "مهلت باقی مانده", type: "text" },
      { name: "payment_plan", label: "برنامه پرداخت", type: "textarea" },
      { name: "followed_up", label: "پیگیری شد؟", type: "checkbox" },
      { name: "status", label: "وضعیت", type: "select", options: statusOptions },
    ],
    orderBy: "due_date IS NULL, due_date, id DESC",
  },
  goals: {
    key: "goals",
    table: "goals",
    title: "اهداف",
    fields: [
      { name: "area", label: "حوزه", type: "select", options: studyWorkAreas, required: true },
      { name: "description", label: "شرح هدف", type: "textarea", required: true },
      { name: "metric", label: "شاخص", type: "text" },
      { name: "start_date", label: "تاریخ شروع", type: "date" },
      { name: "end_date", label: "تاریخ پایان", type: "date" },
      { name: "key_actions", label: "اقدامات کلیدی", type: "textarea" },
      { name: "progress", label: "درصد پیشرفت فعلی", type: "number" },
    ],
    orderBy: "end_date IS NULL, end_date, id DESC",
  },
  mediaWatchlist: {
    key: "mediaWatchlist",
    table: "media_watchlist",
    title: "لیست تماشا / گوش دادن",
    fields: [
      { name: "title", label: "عنوان", type: "text", required: true },
      { name: "type", label: "نوع", type: "select", options: mediaTypes },
      { name: "genre", label: "ژانر", type: "text" },
      { name: "source", label: "منبع", type: "text" },
      { name: "duration", label: "مدت", type: "text" },
      { name: "priority", label: "اولویت", type: "select", options: priorityOptions },
      { name: "status", label: "وضعیت", type: "select", options: statusOptions },
    ],
    orderBy: "id DESC",
  },
  mediaHistory: {
    key: "mediaHistory",
    table: "media_history",
    title: "تاریخچه مشاهده / شنیده شده",
    fields: [
      { name: "finish_date", label: "تاریخ اتمام", type: "date" },
      { name: "type", label: "نوع", type: "select", options: mediaTypes },
      { name: "title", label: "عنوان", type: "text", required: true },
      { name: "rating", label: "امتیاز", type: "number" },
      { name: "positives", label: "نکات مثبت", type: "textarea" },
      { name: "negatives", label: "نکات منفی", type: "textarea" },
      { name: "recommended_by", label: "پیشنهاددهنده", type: "text" },
    ],
    orderBy: "finish_date IS NULL, finish_date DESC, id DESC",
  },
  purchasedBooks: {
    key: "purchasedBooks",
    table: "purchased_books",
    title: "کتاب های خریده شده",
    fields: [
      { name: "title", label: "عنوان", type: "text", required: true },
      { name: "author", label: "نویسنده", type: "text" },
      { name: "translator", label: "مترجم", type: "text" },
      { name: "publisher", label: "ناشر", type: "text" },
      { name: "price", label: "قیمت", type: "number" },
      { name: "purchase_date", label: "تاریخ", type: "date" },
      { name: "reading_status", label: "وضعیت خواندن", type: "select", options: readingStatus },
      { name: "current_page", label: "صفحه فعلی", type: "number" },
    ],
    orderBy: "purchase_date IS NULL, purchase_date DESC, id DESC",
  },
  finishedBooks: {
    key: "finishedBooks",
    table: "finished_books",
    title: "کتاب های خوانده شده",
    fields: [
      { name: "title", label: "عنوان", type: "text", required: true },
      { name: "start_date", label: "تاریخ شروع", type: "date" },
      { name: "end_date", label: "تاریخ پایان", type: "date" },
      { name: "rating", label: "امتیاز", type: "number" },
      { name: "personal_summary", label: "خلاصه شخصی", type: "textarea" },
      { name: "key_takeaways", label: "سه نکته کلیدی", type: "textarea" },
    ],
    orderBy: "end_date IS NULL, end_date DESC, id DESC",
  },
  readingBooks: {
    key: "readingBooks",
    table: "reading_books",
    title: "کتاب های در حال خواندن",
    fields: [
      { name: "title", label: "عنوان", type: "text", required: true },
      { name: "current_page", label: "صفحه فعلی", type: "number" },
      { name: "progress_percent", label: "درصد پیشرفت", type: "number" },
      { name: "finish_goal", label: "هدف اتمام", type: "date" },
      { name: "daily_pages_needed", label: "صفحات روزانه لازم", type: "number" },
      { name: "notes", label: "یادداشت", type: "textarea" },
    ],
    orderBy: "finish_goal IS NULL, finish_goal, id DESC",
  },
  studentCourses: {
    key: "studentCourses",
    table: "student_courses",
    title: "اطلاعات ترم",
    fields: [
      { name: "course_name", label: "نام درس", type: "text", required: true },
      { name: "units", label: "واحد", type: "number" },
      { name: "instructor", label: "استاد", type: "text" },
      { name: "class_time", label: "روز و ساعت کلاس", type: "text" },
      { name: "source", label: "منبع", type: "text" },
    ],
    orderBy: "id DESC",
  },
  studentAssignments: {
    key: "studentAssignments",
    table: "student_assignments",
    title: "تکالیف و پروژه ها",
    fields: [
      { name: "course", label: "درس", type: "text", required: true },
      { name: "title", label: "عنوان تکلیف", type: "text", required: true },
      { name: "assignment_type", label: "نوع", type: "text" },
      { name: "grade", label: "نمره", type: "number" },
      { name: "deadline", label: "ضرب الاجل", type: "date" },
      { name: "status", label: "وضعیت", type: "select", options: statusOptions },
      { name: "progress", label: "درصد تکمیل", type: "number" },
    ],
    orderBy: "deadline IS NULL, deadline, id DESC",
  },
  weeklyStudyPlan: {
    key: "weeklyStudyPlan",
    table: "weekly_study_plan",
    title: "برنامه هفتگی درسی",
    fields: [
      { name: "day_name", label: "روز", type: "text", required: true },
      { name: "time_block", label: "ساعت", type: "text" },
      { name: "course", label: "درس", type: "text" },
      { name: "notes", label: "یادداشت", type: "textarea" },
    ],
    orderBy: "id DESC",
  },
  studentGrades: {
    key: "studentGrades",
    table: "student_grades",
    title: "نمرات",
    fields: [
      { name: "course", label: "درس", type: "text", required: true },
      { name: "midterm", label: "میانترم", type: "number" },
      { name: "final_exam", label: "پایان ترم", type: "number" },
      { name: "practical", label: "عملی", type: "number" },
      { name: "final_score", label: "نهایی", type: "number" },
    ],
    orderBy: "id DESC",
  },
  workProjects: {
    key: "workProjects",
    table: "work_projects",
    title: "پروژه های جاری و وظایف",
    fields: [
      { name: "project_name", label: "نام پروژه", type: "text", required: true },
      { name: "client_team", label: "کارفرما / تیم", type: "text" },
      { name: "deadline", label: "ضرب الاجل", type: "date" },
      { name: "steps", label: "مراحل انجام", type: "textarea" },
      { name: "status_color", label: "وضعیت", type: "select", options: colorStatus },
      { name: "last_action", label: "آخرین اقدام", type: "textarea" },
    ],
    orderBy: "deadline IS NULL, deadline, id DESC",
  },
  workDailyTasks: {
    key: "workDailyTasks",
    table: "work_daily_tasks",
    title: "وظایف روزانه کاری",
    fields: [
      { name: "date", label: "روز", type: "date" },
      { name: "priority_one", label: "کار اولویت 1", type: "text" },
      { name: "priority_two", label: "کار اولویت 2", type: "text" },
    ],
    orderBy: "date IS NULL, date DESC, id DESC",
  },
  workMeetings: {
    key: "workMeetings",
    table: "work_meetings",
    title: "جلسات و مذاکرات",
    fields: [
      { name: "date", label: "تاریخ", type: "date" },
      { name: "topic", label: "موضوع جلسه", type: "text", required: true },
      { name: "decisions", label: "تصمیمات گرفته شده", type: "textarea" },
      { name: "followup_actions", label: "اقدامات پس از جلسه", type: "textarea" },
      { name: "owner", label: "مسئول", type: "text" },
      { name: "deadline", label: "ضرب الاجل", type: "date" },
    ],
    orderBy: "date IS NULL, date DESC, id DESC",
  },
  workDeliveries: {
    key: "workDeliveries",
    table: "work_deliveries",
    title: "مهلت تحویل",
    fields: [
      { name: "due_date", label: "تاریخ", type: "date" },
      { name: "title", label: "کار", type: "text", required: true },
      { name: "notes", label: "توضیحات", type: "textarea" },
      { name: "status", label: "وضعیت", type: "select", options: statusOptions },
    ],
    orderBy: "due_date IS NULL, due_date, id DESC",
  },
  monthlyPerformance: {
    key: "monthlyPerformance",
    table: "monthly_performance",
    title: "ارزیابی عملکرد ماهانه",
    fields: [
      { name: "month_key", label: "ماه", type: "month" },
      { name: "achievements", label: "دستاوردها", type: "textarea" },
      { name: "delays", label: "عقب افتادگی ها", type: "textarea" },
      { name: "new_skill", label: "مهارت جدید یاد گرفته شده", type: "textarea" },
      { name: "improvement_notes", label: "یادداشت بهبود", type: "textarea" },
    ],
    orderBy: "month_key DESC, id DESC",
  },
} satisfies Record<string, TableConfig>;

export const collectionSections: CollectionSection[] = [
  {
    slug: "income",
    title: "بخش درآمد",
    description: "ثبت منبع، مبلغ، وضعیت و تاریخ وصول درآمدها",
    tableKeys: ["incomeEntries"],
  },
  {
    slug: "shopping",
    title: "بخش خرید",
    description: "خریدهای آتی و خریدهای انجام شده",
    tableKeys: ["futurePurchases", "purchaseHistory"],
  },
  {
    slug: "debts",
    title: "بخش بدهی ها",
    description: "بدهی های من به دیگران و بدهی دیگران به من",
    tableKeys: ["debtLedger"],
  },
  {
    slug: "goals",
    title: "بخش اهداف",
    description: "اهداف مالی، کاری، تحصیلی و شخصی با شاخص و پیشرفت",
    tableKeys: ["goals"],
  },
  {
    slug: "media",
    title: "بخش تفریح",
    description: "لیست تماشا/گوش دادن و تاریخچه کامل شده ها",
    tableKeys: ["mediaWatchlist", "mediaHistory"],
  },
  {
    slug: "library",
    title: "بخش کتابخانه",
    description: "کتاب های خریده شده، خوانده شده و در حال خواندن",
    tableKeys: ["purchasedBooks", "finishedBooks", "readingBooks"],
  },
  {
    slug: "student",
    title: "بخش دانشجویی",
    description: "اطلاعات ترم، تکالیف، برنامه هفتگی درسی و نمرات",
    tableKeys: ["studentCourses", "studentAssignments", "weeklyStudyPlan", "studentGrades"],
  },
  {
    slug: "work",
    title: "بخش کاری",
    description: "پروژه ها، وظایف کاری، جلسات، تحویل ها و عملکرد ماهانه",
    tableKeys: ["workProjects", "workDailyTasks", "workMeetings", "workDeliveries", "monthlyPerformance"],
  },
  {
    slug: "habits",
    title: "Habit tracker",
    description: "پیگیری روزانه عادت ها در نمای ماهانه",
    tableKeys: [],
  },
];

export const allTableConfigs = Object.values(tableConfigs);

export function getTableConfig(key: string): TableConfig {
  const config = tableConfigs[key as keyof typeof tableConfigs];
  if (!config) {
    throw new Error(`Unknown table config: ${key}`);
  }
  return config;
}

export function getCollection(slug: string): CollectionSection | undefined {
  return collectionSections.find((section) => section.slug === slug);
}
