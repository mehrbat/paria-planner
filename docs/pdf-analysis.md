# PDF Analysis

Source file: `Me planner ....pdf`

The PDF has 125 pages. Its structure is:

- Page 1: title.
- Pages 2-4: monthly planning.
- Pages 5-9: four weekly planning pages.
- Pages 10-103: daily planning. Pages 11-13 form one complete daily template, then that same three-page template repeats for printing.
- Pages 104-125: grouped ledgers and trackers.

## Implemented Mapping

Monthly:

- `monthly_tasks`: جدول کار های ضروری ماه
- `monthly_goals`: اهداف ماه by مالی، کاری، تحصیلی، شخصی
- `monthly_shopping_items`: جدول خرید ماهانه غیرخوراکی
- `monthly_debt_summaries`: خلاصه بدهی های ماه

Weekly:

- `weekly_shopping_items`: لیست خرید هفته
- `weekly_debts`: بدهی هفته
- `weekly_priorities`: اولویت های درسی / کاری

Daily:

- `daily_schedule`: برنامه ساعت 5 تا 24
- `daily_top_tasks`: سه وظیفه اصلی امروز
- `daily_shopping_list`: لیست خرید امروز
- `daily_purchases`: خرید شده های امروز
- `daily_income`: درآمد امروز
- `daily_debts`: بدهی امروز
- `habits` and `daily_habit_checks`: جدول روزانه عادت ها
- `daily_study_tasks`: وظایف درسی امروز
- `daily_work_tasks`: وظایف کاری روز

Grouped sections:

- Income: `income_entries`
- Shopping: `future_purchases`, `purchase_history`
- Debts: `debt_ledger`
- Goals: `goals`
- Media: `media_watchlist`, `media_history`
- Library: `purchased_books`, `finished_books`, `reading_books`
- Student: `student_courses`, `student_assignments`, `weekly_study_plan`, `student_grades`
- Work: `work_projects`, `work_daily_tasks`, `work_meetings`, `work_deliveries`, `monthly_performance`
- Habit tracker: monthly grid over `habits` and `daily_habit_checks`
