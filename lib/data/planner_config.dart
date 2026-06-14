enum FieldType { text, multiline, date, month, number, select, checkbox }

class FieldConfig {
  const FieldConfig({
    required this.name,
    required this.label,
    required this.type,
    this.required = false,
    this.options = const [],
  });

  final String name;
  final String label;
  final FieldType type;
  final bool required;
  final List<String> options;
}

class TableConfig {
  const TableConfig({
    required this.key,
    required this.table,
    required this.title,
    required this.fields,
    this.contextFields = const [],
    this.orderBy = 'id DESC',
  });

  final String key;
  final String table;
  final String title;
  final List<FieldConfig> fields;
  final List<String> contextFields;
  final String orderBy;
}

class CollectionSection {
  const CollectionSection({
    required this.slug,
    required this.title,
    required this.description,
    required this.tableKeys,
  });

  final String slug;
  final String title;
  final String description;
  final List<String> tableKeys;
}

const statusOptions = ['در انتظار', 'در حال انجام', 'انجام شد', 'لغو شد'];
const priorityOptions = ['1', '2', '3', 'کم', 'متوسط', 'زیاد'];
const studyWorkAreas = ['مالی', 'کاری', 'تحصیلی', 'شخصی'];
const debtDirections = ['من به دیگران', 'دیگران به من'];
const mediaTypes = [
  'تماشا',
  'گوش دادن',
  'فیلم',
  'سریال',
  'پادکست',
  'موسیقی',
  'دوره',
];
const readingStatus = ['نخوانده', 'در حال خواندن', 'خوانده شده', 'رها شده'];
const colorStatus = ['سبز', 'زرد', 'قرمز'];

const tableConfigs = <String, TableConfig>{
  'monthlyTasks': TableConfig(
    key: 'monthlyTasks',
    table: 'monthly_tasks',
    title: 'کارهای ضروری ماه',
    contextFields: ['month_id'],
    orderBy: 'deadline IS NULL, deadline, id DESC',
    fields: [
      FieldConfig(
        name: 'title',
        label: 'کار',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'deadline', label: 'ضرب الاجل', type: FieldType.date),
      FieldConfig(
        name: 'status',
        label: 'وضعیت',
        type: FieldType.select,
        options: statusOptions,
      ),
    ],
  ),
  'monthlyGoals': TableConfig(
    key: 'monthlyGoals',
    table: 'monthly_goals',
    title: 'اهداف ماه',
    contextFields: ['month_id'],
    fields: [
      FieldConfig(
        name: 'area',
        label: 'دسته',
        type: FieldType.select,
        required: true,
        options: studyWorkAreas,
      ),
      FieldConfig(
        name: 'goal',
        label: 'هدف',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'metric',
        label: 'شاخص اندازه گیری',
        type: FieldType.text,
      ),
    ],
  ),
  'monthlyShopping': TableConfig(
    key: 'monthlyShopping',
    table: 'monthly_shopping_items',
    title: 'خرید ماهانه غیرخوراکی',
    contextFields: ['month_id'],
    orderBy: 'purchase_date IS NULL, purchase_date, id DESC',
    fields: [
      FieldConfig(
        name: 'item',
        label: 'کالا',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'budget', label: 'بودجه', type: FieldType.number),
      FieldConfig(
        name: 'purchase_date',
        label: 'تاریخ خرید',
        type: FieldType.date,
      ),
    ],
  ),
  'monthlyDebts': TableConfig(
    key: 'monthlyDebts',
    table: 'monthly_debt_summaries',
    title: 'خلاصه بدهی های ماه',
    contextFields: ['month_id'],
    orderBy: 'due_date IS NULL, due_date, id DESC',
    fields: [
      FieldConfig(
        name: 'person',
        label: 'شخص',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'debt_i_owe',
        label: 'بدهی من به او',
        type: FieldType.number,
      ),
      FieldConfig(
        name: 'debt_owed_to_me',
        label: 'بدهی او به من',
        type: FieldType.number,
      ),
      FieldConfig(name: 'due_date', label: 'سررسید', type: FieldType.date),
      FieldConfig(
        name: 'status',
        label: 'وضعیت',
        type: FieldType.select,
        options: statusOptions,
      ),
    ],
  ),
  'weeklyShopping': TableConfig(
    key: 'weeklyShopping',
    table: 'weekly_shopping_items',
    title: 'لیست خرید هفته',
    contextFields: ['week_id'],
    fields: [
      FieldConfig(
        name: 'item',
        label: 'کالا',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'estimated_price',
        label: 'قیمت تخمینی',
        type: FieldType.number,
      ),
    ],
  ),
  'weeklyDebts': TableConfig(
    key: 'weeklyDebts',
    table: 'weekly_debts',
    title: 'بدهی هفته',
    contextFields: ['week_id'],
    orderBy: 'exact_date IS NULL, exact_date, id DESC',
    fields: [
      FieldConfig(
        name: 'direction',
        label: 'نوع',
        type: FieldType.select,
        required: true,
        options: debtDirections,
      ),
      FieldConfig(
        name: 'person',
        label: 'شخص',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'amount', label: 'مبلغ', type: FieldType.number),
      FieldConfig(
        name: 'exact_date',
        label: 'تاریخ دقیق',
        type: FieldType.date,
      ),
    ],
  ),
  'weeklyPriorities': TableConfig(
    key: 'weeklyPriorities',
    table: 'weekly_priorities',
    title: 'اولویت های درسی / کاری',
    contextFields: ['week_id'],
    fields: [
      FieldConfig(
        name: 'title',
        label: 'اولویت',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'importance',
        label: 'درجه اهمیت',
        type: FieldType.select,
        options: priorityOptions,
      ),
    ],
  ),
  'dailyTopTasks': TableConfig(
    key: 'dailyTopTasks',
    table: 'daily_top_tasks',
    title: 'سه وظیفه اصلی امروز',
    contextFields: ['day_id'],
    orderBy: 'CAST(priority AS INTEGER), id DESC',
    fields: [
      FieldConfig(
        name: 'priority',
        label: 'اولویت',
        type: FieldType.select,
        required: true,
        options: ['1', '2', '3'],
      ),
      FieldConfig(
        name: 'title',
        label: 'کار',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'estimated_time',
        label: 'زمان تخمینی',
        type: FieldType.text,
      ),
    ],
  ),
  'dailyShoppingList': TableConfig(
    key: 'dailyShoppingList',
    table: 'daily_shopping_list',
    title: 'لیست خرید امروز',
    contextFields: ['day_id'],
    fields: [
      FieldConfig(
        name: 'item',
        label: 'کالا',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'quantity', label: 'مقدار', type: FieldType.text),
      FieldConfig(name: 'price', label: 'قیمت', type: FieldType.number),
    ],
  ),
  'dailyPurchases': TableConfig(
    key: 'dailyPurchases',
    table: 'daily_purchases',
    title: 'خرید شده های امروز',
    contextFields: ['day_id'],
    fields: [
      FieldConfig(
        name: 'item',
        label: 'کالا',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'final_price',
        label: 'قیمت نهایی',
        type: FieldType.number,
      ),
      FieldConfig(name: 'store', label: 'محل خرید', type: FieldType.text),
      FieldConfig(name: 'category', label: 'دسته بندی', type: FieldType.text),
    ],
  ),
  'dailyIncome': TableConfig(
    key: 'dailyIncome',
    table: 'daily_income',
    title: 'درآمد امروز',
    contextFields: ['day_id'],
    fields: [
      FieldConfig(
        name: 'source',
        label: 'منبع',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'amount', label: 'مبلغ', type: FieldType.number),
      FieldConfig(name: 'notes', label: 'توضیحات', type: FieldType.multiline),
    ],
  ),
  'dailyDebts': TableConfig(
    key: 'dailyDebts',
    table: 'daily_debts',
    title: 'بدهی امروز',
    contextFields: ['day_id'],
    orderBy: 'settlement_date IS NULL, settlement_date, id DESC',
    fields: [
      FieldConfig(
        name: 'direction',
        label: 'نوع',
        type: FieldType.select,
        required: true,
        options: debtDirections,
      ),
      FieldConfig(
        name: 'person',
        label: 'شخص',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'amount', label: 'مبلغ', type: FieldType.number),
      FieldConfig(
        name: 'settlement_date',
        label: 'تاریخ تسویه',
        type: FieldType.date,
      ),
    ],
  ),
  'dailyStudyTasks': TableConfig(
    key: 'dailyStudyTasks',
    table: 'daily_study_tasks',
    title: 'وظایف درسی امروز',
    contextFields: ['day_id'],
    fields: [
      FieldConfig(
        name: 'course',
        label: 'درس',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'task',
        label: 'مبحث / تکلیف',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'required_time',
        label: 'زمان لازم',
        type: FieldType.text,
      ),
      FieldConfig(
        name: 'status',
        label: 'وضعیت',
        type: FieldType.select,
        options: statusOptions,
      ),
    ],
  ),
  'dailyWorkTasks': TableConfig(
    key: 'dailyWorkTasks',
    table: 'daily_work_tasks',
    title: 'وظایف کاری روز',
    contextFields: ['day_id'],
    orderBy: 'CAST(priority AS INTEGER), id DESC',
    fields: [
      FieldConfig(
        name: 'title',
        label: 'کار',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'priority',
        label: 'اولویت',
        type: FieldType.select,
        options: ['1', '2', '3'],
      ),
      FieldConfig(
        name: 'required_time',
        label: 'زمان لازم',
        type: FieldType.text,
      ),
      FieldConfig(
        name: 'status',
        label: 'وضعیت',
        type: FieldType.select,
        options: statusOptions,
      ),
    ],
  ),
  'incomeEntries': TableConfig(
    key: 'incomeEntries',
    table: 'income_entries',
    title: 'درآمدها',
    orderBy: 'date IS NULL, date DESC, id DESC',
    fields: [
      FieldConfig(name: 'date', label: 'تاریخ', type: FieldType.date),
      FieldConfig(
        name: 'source',
        label: 'منبع درآمد',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'amount', label: 'مبلغ', type: FieldType.number),
      FieldConfig(
        name: 'status',
        label: 'وضعیت',
        type: FieldType.select,
        options: statusOptions,
      ),
      FieldConfig(
        name: 'collection_date',
        label: 'تاریخ وصول',
        type: FieldType.date,
      ),
      FieldConfig(name: 'notes', label: 'توضیحات', type: FieldType.multiline),
    ],
  ),
  'futurePurchases': TableConfig(
    key: 'futurePurchases',
    table: 'future_purchases',
    title: 'لیست خرید آتی',
    orderBy: 'needed_date IS NULL, needed_date, id DESC',
    fields: [
      FieldConfig(
        name: 'item',
        label: 'کالا',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'category', label: 'دسته بندی', type: FieldType.text),
      FieldConfig(
        name: 'priority',
        label: 'اولویت',
        type: FieldType.select,
        options: priorityOptions,
      ),
      FieldConfig(name: 'budget', label: 'بودجه', type: FieldType.number),
      FieldConfig(
        name: 'needed_date',
        label: 'تاریخ نیاز',
        type: FieldType.date,
      ),
      FieldConfig(name: 'store', label: 'فروشگاه', type: FieldType.text),
    ],
  ),
  'purchaseHistory': TableConfig(
    key: 'purchaseHistory',
    table: 'purchase_history',
    title: 'خرید شده ها',
    orderBy: 'purchase_date IS NULL, purchase_date DESC, id DESC',
    fields: [
      FieldConfig(
        name: 'purchase_date',
        label: 'تاریخ خرید',
        type: FieldType.date,
      ),
      FieldConfig(
        name: 'item',
        label: 'کالا',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'final_price',
        label: 'قیمت نهایی',
        type: FieldType.number,
      ),
      FieldConfig(name: 'store', label: 'محل خرید', type: FieldType.text),
      FieldConfig(name: 'category', label: 'دسته بندی', type: FieldType.text),
      FieldConfig(
        name: 'has_receipt',
        label: 'رسید؟',
        type: FieldType.checkbox,
      ),
    ],
  ),
  'debtLedger': TableConfig(
    key: 'debtLedger',
    table: 'debt_ledger',
    title: 'بدهی ها',
    orderBy: 'due_date IS NULL, due_date, id DESC',
    fields: [
      FieldConfig(
        name: 'direction',
        label: 'نوع',
        type: FieldType.select,
        required: true,
        options: debtDirections,
      ),
      FieldConfig(
        name: 'person',
        label: 'شخص',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'amount', label: 'مبلغ', type: FieldType.number),
      FieldConfig(name: 'loan_date', label: 'تاریخ قرض', type: FieldType.date),
      FieldConfig(
        name: 'due_date',
        label: 'تاریخ سررسید',
        type: FieldType.date,
      ),
      FieldConfig(
        name: 'remaining_deadline',
        label: 'مهلت باقی مانده',
        type: FieldType.text,
      ),
      FieldConfig(
        name: 'payment_plan',
        label: 'برنامه پرداخت',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'followed_up',
        label: 'پیگیری شد؟',
        type: FieldType.checkbox,
      ),
      FieldConfig(
        name: 'status',
        label: 'وضعیت',
        type: FieldType.select,
        options: statusOptions,
      ),
    ],
  ),
  'goals': TableConfig(
    key: 'goals',
    table: 'goals',
    title: 'اهداف',
    orderBy: 'end_date IS NULL, end_date, id DESC',
    fields: [
      FieldConfig(
        name: 'area',
        label: 'حوزه',
        type: FieldType.select,
        required: true,
        options: studyWorkAreas,
      ),
      FieldConfig(
        name: 'description',
        label: 'شرح هدف',
        type: FieldType.multiline,
        required: true,
      ),
      FieldConfig(name: 'metric', label: 'شاخص', type: FieldType.text),
      FieldConfig(
        name: 'start_date',
        label: 'تاریخ شروع',
        type: FieldType.date,
      ),
      FieldConfig(name: 'end_date', label: 'تاریخ پایان', type: FieldType.date),
      FieldConfig(
        name: 'key_actions',
        label: 'اقدامات کلیدی',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'progress',
        label: 'درصد پیشرفت فعلی',
        type: FieldType.number,
      ),
    ],
  ),
  'mediaWatchlist': TableConfig(
    key: 'mediaWatchlist',
    table: 'media_watchlist',
    title: 'لیست تماشا / گوش دادن',
    fields: [
      FieldConfig(
        name: 'title',
        label: 'عنوان',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'type',
        label: 'نوع',
        type: FieldType.select,
        options: mediaTypes,
      ),
      FieldConfig(name: 'genre', label: 'ژانر', type: FieldType.text),
      FieldConfig(name: 'source', label: 'منبع', type: FieldType.text),
      FieldConfig(name: 'duration', label: 'مدت', type: FieldType.text),
      FieldConfig(
        name: 'priority',
        label: 'اولویت',
        type: FieldType.select,
        options: priorityOptions,
      ),
      FieldConfig(
        name: 'status',
        label: 'وضعیت',
        type: FieldType.select,
        options: statusOptions,
      ),
    ],
  ),
  'mediaHistory': TableConfig(
    key: 'mediaHistory',
    table: 'media_history',
    title: 'تاریخچه مشاهده / شنیده شده',
    orderBy: 'finish_date IS NULL, finish_date DESC, id DESC',
    fields: [
      FieldConfig(
        name: 'finish_date',
        label: 'تاریخ اتمام',
        type: FieldType.date,
      ),
      FieldConfig(
        name: 'type',
        label: 'نوع',
        type: FieldType.select,
        options: mediaTypes,
      ),
      FieldConfig(
        name: 'title',
        label: 'عنوان',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'rating', label: 'امتیاز', type: FieldType.number),
      FieldConfig(
        name: 'positives',
        label: 'نکات مثبت',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'negatives',
        label: 'نکات منفی',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'recommended_by',
        label: 'پیشنهاددهنده',
        type: FieldType.text,
      ),
    ],
  ),
  'purchasedBooks': TableConfig(
    key: 'purchasedBooks',
    table: 'purchased_books',
    title: 'کتاب های خریده شده',
    orderBy: 'purchase_date IS NULL, purchase_date DESC, id DESC',
    fields: [
      FieldConfig(
        name: 'title',
        label: 'عنوان',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'author', label: 'نویسنده', type: FieldType.text),
      FieldConfig(name: 'translator', label: 'مترجم', type: FieldType.text),
      FieldConfig(name: 'publisher', label: 'ناشر', type: FieldType.text),
      FieldConfig(name: 'price', label: 'قیمت', type: FieldType.number),
      FieldConfig(name: 'purchase_date', label: 'تاریخ', type: FieldType.date),
      FieldConfig(
        name: 'reading_status',
        label: 'وضعیت خواندن',
        type: FieldType.select,
        options: readingStatus,
      ),
      FieldConfig(
        name: 'current_page',
        label: 'صفحه فعلی',
        type: FieldType.number,
      ),
    ],
  ),
  'finishedBooks': TableConfig(
    key: 'finishedBooks',
    table: 'finished_books',
    title: 'کتاب های خوانده شده',
    orderBy: 'end_date IS NULL, end_date DESC, id DESC',
    fields: [
      FieldConfig(
        name: 'title',
        label: 'عنوان',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'start_date',
        label: 'تاریخ شروع',
        type: FieldType.date,
      ),
      FieldConfig(name: 'end_date', label: 'تاریخ پایان', type: FieldType.date),
      FieldConfig(name: 'rating', label: 'امتیاز', type: FieldType.number),
      FieldConfig(
        name: 'personal_summary',
        label: 'خلاصه شخصی',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'key_takeaways',
        label: 'سه نکته کلیدی',
        type: FieldType.multiline,
      ),
    ],
  ),
  'readingBooks': TableConfig(
    key: 'readingBooks',
    table: 'reading_books',
    title: 'کتاب های در حال خواندن',
    orderBy: 'finish_goal IS NULL, finish_goal, id DESC',
    fields: [
      FieldConfig(
        name: 'title',
        label: 'عنوان',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'current_page',
        label: 'صفحه فعلی',
        type: FieldType.number,
      ),
      FieldConfig(
        name: 'progress_percent',
        label: 'درصد پیشرفت',
        type: FieldType.number,
      ),
      FieldConfig(
        name: 'finish_goal',
        label: 'هدف اتمام',
        type: FieldType.date,
      ),
      FieldConfig(
        name: 'daily_pages_needed',
        label: 'صفحات روزانه لازم',
        type: FieldType.number,
      ),
      FieldConfig(name: 'notes', label: 'یادداشت', type: FieldType.multiline),
    ],
  ),
  'studentCourses': TableConfig(
    key: 'studentCourses',
    table: 'student_courses',
    title: 'اطلاعات ترم',
    fields: [
      FieldConfig(
        name: 'course_name',
        label: 'نام درس',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'units', label: 'واحد', type: FieldType.number),
      FieldConfig(name: 'instructor', label: 'استاد', type: FieldType.text),
      FieldConfig(
        name: 'class_time',
        label: 'روز و ساعت کلاس',
        type: FieldType.text,
      ),
      FieldConfig(name: 'source', label: 'منبع', type: FieldType.text),
    ],
  ),
  'studentAssignments': TableConfig(
    key: 'studentAssignments',
    table: 'student_assignments',
    title: 'تکالیف و پروژه ها',
    orderBy: 'deadline IS NULL, deadline, id DESC',
    fields: [
      FieldConfig(
        name: 'course',
        label: 'درس',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'title',
        label: 'عنوان تکلیف',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'assignment_type', label: 'نوع', type: FieldType.text),
      FieldConfig(name: 'grade', label: 'نمره', type: FieldType.number),
      FieldConfig(name: 'deadline', label: 'ضرب الاجل', type: FieldType.date),
      FieldConfig(
        name: 'status',
        label: 'وضعیت',
        type: FieldType.select,
        options: statusOptions,
      ),
      FieldConfig(
        name: 'progress',
        label: 'درصد تکمیل',
        type: FieldType.number,
      ),
    ],
  ),
  'weeklyStudyPlan': TableConfig(
    key: 'weeklyStudyPlan',
    table: 'weekly_study_plan',
    title: 'برنامه هفتگی درسی',
    fields: [
      FieldConfig(
        name: 'day_name',
        label: 'روز',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'time_block', label: 'ساعت', type: FieldType.text),
      FieldConfig(name: 'course', label: 'درس', type: FieldType.text),
      FieldConfig(name: 'notes', label: 'یادداشت', type: FieldType.multiline),
    ],
  ),
  'studentGrades': TableConfig(
    key: 'studentGrades',
    table: 'student_grades',
    title: 'نمرات',
    fields: [
      FieldConfig(
        name: 'course',
        label: 'درس',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'midterm', label: 'میانترم', type: FieldType.number),
      FieldConfig(
        name: 'final_exam',
        label: 'پایان ترم',
        type: FieldType.number,
      ),
      FieldConfig(name: 'practical', label: 'عملی', type: FieldType.number),
      FieldConfig(name: 'final_score', label: 'نهایی', type: FieldType.number),
    ],
  ),
  'workProjects': TableConfig(
    key: 'workProjects',
    table: 'work_projects',
    title: 'پروژه های جاری و وظایف',
    orderBy: 'deadline IS NULL, deadline, id DESC',
    fields: [
      FieldConfig(
        name: 'project_name',
        label: 'نام پروژه',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'client_team',
        label: 'کارفرما / تیم',
        type: FieldType.text,
      ),
      FieldConfig(name: 'deadline', label: 'ضرب الاجل', type: FieldType.date),
      FieldConfig(
        name: 'steps',
        label: 'مراحل انجام',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'status_color',
        label: 'وضعیت',
        type: FieldType.select,
        options: colorStatus,
      ),
      FieldConfig(
        name: 'last_action',
        label: 'آخرین اقدام',
        type: FieldType.multiline,
      ),
    ],
  ),
  'workDailyTasks': TableConfig(
    key: 'workDailyTasks',
    table: 'work_daily_tasks',
    title: 'وظایف روزانه کاری',
    orderBy: 'date IS NULL, date DESC, id DESC',
    fields: [
      FieldConfig(name: 'date', label: 'روز', type: FieldType.date),
      FieldConfig(
        name: 'priority_one',
        label: 'کار اولویت 1',
        type: FieldType.text,
      ),
      FieldConfig(
        name: 'priority_two',
        label: 'کار اولویت 2',
        type: FieldType.text,
      ),
    ],
  ),
  'workMeetings': TableConfig(
    key: 'workMeetings',
    table: 'work_meetings',
    title: 'جلسات و مذاکرات',
    orderBy: 'date IS NULL, date DESC, id DESC',
    fields: [
      FieldConfig(name: 'date', label: 'تاریخ', type: FieldType.date),
      FieldConfig(
        name: 'topic',
        label: 'موضوع جلسه',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(
        name: 'decisions',
        label: 'تصمیمات گرفته شده',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'followup_actions',
        label: 'اقدامات پس از جلسه',
        type: FieldType.multiline,
      ),
      FieldConfig(name: 'owner', label: 'مسئول', type: FieldType.text),
      FieldConfig(name: 'deadline', label: 'ضرب الاجل', type: FieldType.date),
    ],
  ),
  'workDeliveries': TableConfig(
    key: 'workDeliveries',
    table: 'work_deliveries',
    title: 'مهلت تحویل',
    orderBy: 'due_date IS NULL, due_date, id DESC',
    fields: [
      FieldConfig(name: 'due_date', label: 'تاریخ', type: FieldType.date),
      FieldConfig(
        name: 'title',
        label: 'کار',
        type: FieldType.text,
        required: true,
      ),
      FieldConfig(name: 'notes', label: 'توضیحات', type: FieldType.multiline),
      FieldConfig(
        name: 'status',
        label: 'وضعیت',
        type: FieldType.select,
        options: statusOptions,
      ),
    ],
  ),
  'monthlyPerformance': TableConfig(
    key: 'monthlyPerformance',
    table: 'monthly_performance',
    title: 'ارزیابی عملکرد ماهانه',
    orderBy: 'month_key DESC, id DESC',
    fields: [
      FieldConfig(name: 'month_key', label: 'ماه', type: FieldType.month),
      FieldConfig(
        name: 'achievements',
        label: 'دستاوردها',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'delays',
        label: 'عقب افتادگی ها',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'new_skill',
        label: 'مهارت جدید یاد گرفته شده',
        type: FieldType.multiline,
      ),
      FieldConfig(
        name: 'improvement_notes',
        label: 'یادداشت بهبود',
        type: FieldType.multiline,
      ),
    ],
  ),
};

const collectionSections = <CollectionSection>[
  CollectionSection(
    slug: 'income',
    title: 'بخش درآمد',
    description: 'ثبت منبع، مبلغ، وضعیت و تاریخ وصول درآمدها',
    tableKeys: ['incomeEntries'],
  ),
  CollectionSection(
    slug: 'shopping',
    title: 'بخش خرید',
    description: 'خریدهای آتی و خریدهای انجام شده',
    tableKeys: ['futurePurchases', 'purchaseHistory'],
  ),
  CollectionSection(
    slug: 'debts',
    title: 'بخش بدهی ها',
    description: 'بدهی های من به دیگران و بدهی دیگران به من',
    tableKeys: ['debtLedger'],
  ),
  CollectionSection(
    slug: 'goals',
    title: 'بخش اهداف',
    description: 'اهداف مالی، کاری، تحصیلی و شخصی با شاخص و پیشرفت',
    tableKeys: ['goals'],
  ),
  CollectionSection(
    slug: 'media',
    title: 'بخش تفریح',
    description: 'لیست تماشا/گوش دادن و تاریخچه کامل شده ها',
    tableKeys: ['mediaWatchlist', 'mediaHistory'],
  ),
  CollectionSection(
    slug: 'library',
    title: 'بخش کتابخانه',
    description: 'کتاب های خریده شده، خوانده شده و در حال خواندن',
    tableKeys: ['purchasedBooks', 'finishedBooks', 'readingBooks'],
  ),
  CollectionSection(
    slug: 'student',
    title: 'بخش دانشجویی',
    description: 'اطلاعات ترم، تکالیف، برنامه هفتگی درسی و نمرات',
    tableKeys: [
      'studentCourses',
      'studentAssignments',
      'weeklyStudyPlan',
      'studentGrades',
    ],
  ),
  CollectionSection(
    slug: 'work',
    title: 'بخش کاری',
    description: 'پروژه ها، وظایف کاری، جلسات، تحویل ها و عملکرد ماهانه',
    tableKeys: [
      'workProjects',
      'workDailyTasks',
      'workMeetings',
      'workDeliveries',
      'monthlyPerformance',
    ],
  ),
  CollectionSection(
    slug: 'habits',
    title: 'Habit tracker',
    description: 'پیگیری روزانه عادت ها در نمای ماهانه',
    tableKeys: [],
  ),
];

List<CollectionSection> get allCollectionSections => collectionSections;

List<TableConfig> get allTableConfigs =>
    tableConfigs.values.toList(growable: false);

TableConfig tableConfig(String key) {
  final config = tableConfigs[key];
  if (config == null) {
    throw ArgumentError('Unknown table config: $key');
  }
  return config;
}

CollectionSection collectionSection(String slug) {
  return collectionSections.firstWhere((section) => section.slug == slug);
}
