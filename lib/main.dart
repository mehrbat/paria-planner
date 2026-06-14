import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/planner_config.dart';
import 'data/planner_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PlannerApp());
}

class PlannerApp extends StatefulWidget {
  const PlannerApp({super.key, this.databaseFuture});

  final Future<PlannerDatabase>? databaseFuture;

  @override
  State<PlannerApp> createState() => _PlannerAppState();
}

class _PlannerAppState extends State<PlannerApp> {
  late final Future<PlannerDatabase> _databaseFuture;

  @override
  void initState() {
    super.initState();
    _databaseFuture = widget.databaseFuture ?? PlannerDatabase.open();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Me Planner',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xfff7f8f5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff0f7f76),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Color(0xfff7f8f5),
          foregroundColor: Color(0xff17211f),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xffdde5df)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xffd7e0da)),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
      ),
      home: FutureBuilder<PlannerDatabase>(
        future: _databaseFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return LoadingScaffold(
              title: 'خطا',
              message: 'باز کردن پایگاه داده ممکن نشد: ${snapshot.error}',
            );
          }
          if (!snapshot.hasData) {
            return const LoadingScaffold(
              title: 'Me Planner',
              message: 'در حال آماده سازی...',
            );
          }
          return DashboardScreen(db: snapshot.data!);
        },
      ),
    );
  }
}

class LoadingScaffold extends StatelessWidget {
  const LoadingScaffold({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 18),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class PlannerScaffold extends StatelessWidget {
  const PlannerScaffold({
    super.key,
    required this.db,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
  });

  final PlannerDatabase db;
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      drawer: PlannerDrawer(db: db),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (subtitle != null) ...[
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xff5d6b66),
                ),
              ),
              const SizedBox(height: 16),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

class PlannerDrawer extends StatelessWidget {
  const PlannerDrawer({super.key, required this.db});

  final PlannerDatabase db;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xff0f7f76),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'M',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Me Planner',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'برنامه ریز محلی',
                          style: TextStyle(color: Color(0xff66736e)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _DrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'داشبورد',
              onTap: () => _replace(context, DashboardScreen(db: db)),
            ),
            _DrawerItem(
              icon: Icons.calendar_month_outlined,
              title: 'ماهانه',
              onTap: () => _replace(context, MonthScreen(db: db)),
            ),
            _DrawerItem(
              icon: Icons.view_week_outlined,
              title: 'هفتگی',
              onTap: () => _replace(context, WeekScreen(db: db)),
            ),
            _DrawerItem(
              icon: Icons.today_outlined,
              title: 'روزانه',
              onTap: () => _replace(context, DayScreen(db: db)),
            ),
            const Divider(height: 26),
            for (final section in allCollectionSections)
              _DrawerItem(
                icon: _sectionIcon(section.slug),
                title: section.title,
                onTap: () => _replace(
                  context,
                  CollectionScreen(db: db, slug: section.slug),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _replace(BuildContext context, Widget screen) {
    Navigator.of(context).pop();
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => screen));
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
      visualDensity: VisualDensity.compact,
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.db});

  final PlannerDatabase db;

  @override
  Widget build(BuildContext context) {
    return PlannerScaffold(
      db: db,
      title: 'داشبورد',
      subtitle:
          'برنامه ماهانه، هفتگی، روزانه و بخش های تکمیلی در یک پایگاه داده محلی ذخیره می شوند.',
      children: [
        FutureBuilder<DashboardStats>(
          future: Future(db.getDashboardStats),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SectionCard(child: LinearProgressIndicator());
            }
            final stats = snapshot.data!;
            return GridView.count(
              crossAxisCount: MediaQuery.sizeOf(context).width > 520 ? 3 : 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.55,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                StatTile(
                  label: 'کارهای ماه',
                  value: stats.monthlyTasks,
                  icon: Icons.event_note_outlined,
                ),
                StatTile(
                  label: 'اولویت های هفته',
                  value: stats.weeklyPriorities,
                  icon: Icons.flag_outlined,
                ),
                StatTile(
                  label: 'کارهای روز',
                  value: stats.dailyTasks,
                  icon: Icons.checklist_rtl_outlined,
                ),
                StatTile(
                  label: 'اهداف',
                  value: stats.goals,
                  icon: Icons.track_changes_outlined,
                ),
                StatTile(
                  label: 'بدهی ها',
                  value: stats.debts,
                  icon: Icons.account_balance_wallet_outlined,
                ),
                StatTile(
                  label: 'عادت ها',
                  value: stats.habits,
                  icon: Icons.done_all_outlined,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            QuickButton(
              icon: Icons.calendar_month_outlined,
              label: 'برنامه ماهانه',
              onTap: () => _push(context, MonthScreen(db: db)),
            ),
            QuickButton(
              icon: Icons.view_week_outlined,
              label: 'برنامه هفتگی',
              onTap: () => _push(context, WeekScreen(db: db)),
            ),
            QuickButton(
              icon: Icons.today_outlined,
              label: 'فرم روزانه',
              onTap: () => _push(context, DayScreen(db: db)),
            ),
            QuickButton(
              icon: Icons.done_all_outlined,
              label: 'Habit tracker',
              onTap: () =>
                  _push(context, CollectionScreen(db: db, slug: 'habits')),
            ),
          ],
        ),
        if (db.path != null) ...[
          const SizedBox(height: 18),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'فایل پایگاه داده',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SelectableText(
                  db.path!,
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: const Color(0xff0f7f76)),
          Text(
            value.toString(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: const Color(0xff17211f),
            ),
          ),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class QuickButton extends StatelessWidget {
  const QuickButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xff0f7f76),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class MonthScreen extends StatefulWidget {
  const MonthScreen({super.key, required this.db});

  final PlannerDatabase db;

  @override
  State<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends State<MonthScreen> {
  late String _monthKey;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _monthKey = todayMonthKey();
    _controller = TextEditingController(text: _monthKey);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final month = widget.db.ensureMonth(_monthKey);
    final monthId = month['id'] as int;
    return PlannerScaffold(
      db: widget.db,
      title: 'برنامه ماهانه',
      subtitle: 'ماه مورد نظر را از تقویم انتخاب کنید.',
      children: [
        PeriodCard(
          child: Row(
            children: [
              IconButton(
                tooltip: 'ماه قبل',
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_right),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  readOnly: true,
                  onTap: _pickMonth,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: 'ماه',
                    suffixIcon: IconButton(
                      tooltip: 'انتخاب ماه',
                      onPressed: _pickMonth,
                      icon: const Icon(Icons.calendar_month_outlined),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'ماه جاری',
                onPressed: () => _applyMonth(todayMonthKey()),
                icon: const Icon(Icons.today_outlined),
              ),
              IconButton(
                tooltip: 'ماه بعد',
                onPressed: () => _shiftMonth(1),
                icon: const Icon(Icons.chevron_left),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final key in [
          'monthlyTasks',
          'monthlyGoals',
          'monthlyShopping',
          'monthlyDebts',
        ]) ...[
          DataSection(
            key: ValueKey('$key-$_monthKey'),
            db: widget.db,
            config: tableConfig(key),
            context: {'month_id': monthId},
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  void _applyMonth(String value) {
    setState(() {
      _monthKey = value.trim().isEmpty ? todayMonthKey() : value.trim();
      _controller.text = _monthKey;
    });
  }

  void _shiftMonth(int delta) {
    final parts = _monthKey.split('-').map(int.tryParse).toList();
    final year = parts.isNotEmpty && parts[0] != null
        ? parts[0]!
        : DateTime.now().year;
    final month = parts.length > 1 && parts[1] != null
        ? parts[1]!
        : DateTime.now().month;
    final next = DateTime(year, month + delta, 1);
    setState(() {
      _monthKey = monthKey(next);
      _controller.text = _monthKey;
    });
  }

  Future<void> _pickMonth() async {
    final picked = await showPlannerMonthPicker(
      context,
      initialValue: _monthKey,
    );
    if (picked != null) {
      _applyMonth(picked);
    }
  }
}

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key, required this.db});

  final PlannerDatabase db;

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  late String _monthKey;
  late final TextEditingController _controller;
  int _weekNumber = 1;

  @override
  void initState() {
    super.initState();
    _monthKey = todayMonthKey();
    _controller = TextEditingController(text: _monthKey);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final week = widget.db.ensureWeek(_monthKey, _weekNumber);
    final weekId = week['id'] as int;
    return PlannerScaffold(
      db: widget.db,
      title: 'برنامه هفتگی',
      subtitle: 'برای هر ماه چهار هفته جداگانه نگهداری می شود.',
      children: [
        PeriodCard(
          child: Column(
            children: [
              TextField(
                controller: _controller,
                readOnly: true,
                onTap: _pickMonth,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: 'ماه',
                  suffixIcon: IconButton(
                    tooltip: 'انتخاب ماه',
                    onPressed: _pickMonth,
                    icon: const Icon(Icons.calendar_month_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 1, label: Text('هفته 1')),
                  ButtonSegment(value: 2, label: Text('هفته 2')),
                  ButtonSegment(value: 3, label: Text('هفته 3')),
                  ButtonSegment(value: 4, label: Text('هفته 4')),
                ],
                selected: {_weekNumber},
                onSelectionChanged: (value) {
                  setState(() {
                    _weekNumber = value.first;
                    _applyMonth(_controller.text);
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final key in [
          'weeklyShopping',
          'weeklyDebts',
          'weeklyPriorities',
        ]) ...[
          DataSection(
            key: ValueKey('$key-$_monthKey-$_weekNumber'),
            db: widget.db,
            config: tableConfig(key),
            context: {'week_id': weekId},
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  void _applyMonth(String value) {
    setState(() {
      _monthKey = value.trim().isEmpty ? todayMonthKey() : value.trim();
      _controller.text = _monthKey;
    });
  }

  Future<void> _pickMonth() async {
    final picked = await showPlannerMonthPicker(
      context,
      initialValue: _monthKey,
    );
    if (picked != null) {
      _applyMonth(picked);
    }
  }
}

class DayScreen extends StatefulWidget {
  const DayScreen({super.key, required this.db});

  final PlannerDatabase db;

  @override
  State<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends State<DayScreen> {
  late String _dateKey;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _dateKey = todayDateKey();
    _controller = TextEditingController(text: _dateKey);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.db.ensureDay(_dateKey);
    final dayId = day['id'] as int;
    final weekday = (day['weekday'] ?? '').toString();
    return PlannerScaffold(
      db: widget.db,
      title: 'برنامه روزانه',
      subtitle:
          'یک فرم روزانه قابل استفاده برای هر روز تقویم؛ تکرارهای چاپی PDF در پایگاه داده تکرار نشده اند.',
      children: [
        PeriodCard(
          child: Row(
            children: [
              IconButton(
                tooltip: 'روز قبل',
                onPressed: () => _shiftDay(-1),
                icon: const Icon(Icons.chevron_right),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  readOnly: true,
                  onTap: _pickDate,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: 'تاریخ',
                    helperText: weekday,
                    suffixIcon: IconButton(
                      tooltip: 'انتخاب تاریخ',
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event_outlined),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'امروز',
                onPressed: () => _applyDate(todayDateKey()),
                icon: const Icon(Icons.today_outlined),
              ),
              IconButton(
                tooltip: 'روز بعد',
                onPressed: () => _shiftDay(1),
                icon: const Icon(Icons.chevron_left),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        DailyScheduleSection(
          key: ValueKey('schedule-$_dateKey'),
          db: widget.db,
          dayId: dayId,
        ),
        const SizedBox(height: 14),
        DailyHabitsSection(
          key: ValueKey('habits-$_dateKey'),
          db: widget.db,
          dayId: dayId,
        ),
        const SizedBox(height: 14),
        for (final key in [
          'dailyTopTasks',
          'dailyShoppingList',
          'dailyPurchases',
          'dailyIncome',
          'dailyDebts',
          'dailyStudyTasks',
          'dailyWorkTasks',
        ]) ...[
          DataSection(
            key: ValueKey('$key-$_dateKey'),
            db: widget.db,
            config: tableConfig(key),
            context: {'day_id': dayId},
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  void _applyDate(String value) {
    setState(() {
      _dateKey = value.trim().isEmpty ? todayDateKey() : value.trim();
      _controller.text = _dateKey;
    });
  }

  void _shiftDay(int delta) {
    final parsed = DateTime.tryParse('${_dateKey}T12:00:00') ?? DateTime.now();
    final next = parsed.add(Duration(days: delta));
    setState(() {
      _dateKey = dateKey(next);
      _controller.text = _dateKey;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showPlannerDatePicker(context, initialValue: _dateKey);
    if (picked != null) {
      _applyDate(picked);
    }
  }
}

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key, required this.db, required this.slug});

  final PlannerDatabase db;
  final String slug;

  @override
  Widget build(BuildContext context) {
    final section = collectionSection(slug);
    if (slug == 'habits') {
      return HabitTrackerScreen(db: db);
    }
    return PlannerScaffold(
      db: db,
      title: section.title,
      subtitle: section.description,
      children: [
        for (final key in section.tableKeys) ...[
          DataSection(db: db, config: tableConfig(key)),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class DataSection extends StatefulWidget {
  const DataSection({
    super.key,
    required this.db,
    required this.config,
    this.context = const {},
  });

  final PlannerDatabase db;
  final TableConfig config;
  final Map<String, Object?> context;

  @override
  State<DataSection> createState() => _DataSectionState();
}

class _DataSectionState extends State<DataSection> {
  @override
  Widget build(BuildContext context) {
    final rows = widget.db.selectRows(widget.config, context: widget.context);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.config.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton.filled(
                tooltip: 'افزودن',
                onPressed: () => _showForm(),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (rows.isEmpty)
            const EmptyState()
          else
            Column(
              children: [
                for (final row in rows) ...[
                  RecordCard(
                    config: widget.config,
                    row: row,
                    onEdit: () => _showForm(row: row),
                    onDelete: () => _delete(row['id'] as int),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _showForm({PlannerRow? row}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return RecordForm(
          title: row == null
              ? 'افزودن ${widget.config.title}'
              : 'ویرایش ${widget.config.title}',
          config: widget.config,
          row: row,
          onSave: (values) {
            if (row == null) {
              widget.db.insertRecord(
                widget.config,
                values,
                context: widget.context,
              );
            } else {
              widget.db.updateRecord(widget.config, row['id'] as int, values);
            }
          },
        );
      },
    );
    if (saved == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _delete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('حذف شود؟'),
          content: const Text('این مورد از پایگاه داده حذف می شود.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      widget.db.deleteRecord(widget.config, id);
      if (mounted) {
        setState(() {});
      }
    }
  }
}

class RecordCard extends StatelessWidget {
  const RecordCard({
    super.key,
    required this.config,
    required this.row,
    required this.onEdit,
    required this.onDelete,
  });

  final TableConfig config;
  final PlannerRow row;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final titleField = config.fields.firstWhere(
      (field) => field.required,
      orElse: () => config.fields.first,
    );
    final title = _displayValue(titleField, row[titleField.name]);
    final chips = config.fields.where((field) {
      final value = _displayValue(field, row[field.name]);
      return field.name != titleField.name && value.trim().isNotEmpty;
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title.isEmpty ? config.title : title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'ویرایش',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'حذف',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            if (chips.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final field in chips)
                    InfoChip(
                      label: field.label,
                      value: _displayValue(field, row[field.name]),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xffedf4ef),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

class RecordForm extends StatefulWidget {
  const RecordForm({
    super.key,
    required this.title,
    required this.config,
    required this.onSave,
    this.row,
  });

  final String title;
  final TableConfig config;
  final PlannerRow? row;
  final ValueChanged<Map<String, Object?>> onSave;

  @override
  State<RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<RecordForm> {
  final _formKey = GlobalKey<FormState>();
  final _textControllers = <String, TextEditingController>{};
  final _checkboxValues = <String, bool>{};
  final _selectValues = <String, String?>{};

  @override
  void initState() {
    super.initState();
    for (final field in widget.config.fields) {
      final value = widget.row?[field.name];
      if (field.type == FieldType.checkbox) {
        _checkboxValues[field.name] = value == true || value == 1;
      } else if (field.type == FieldType.select) {
        final text = value?.toString();
        _selectValues[field.name] = field.options.contains(text) ? text : null;
      } else {
        _textControllers[field.name] = TextEditingController(
          text: value?.toString() ?? '',
        );
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'بستن',
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (final field in widget.config.fields) ...[
                _buildField(field),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('ذخیره'),
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xff0f7f76),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(FieldConfig field) {
    if (field.type == FieldType.select) {
      return DropdownButtonFormField<String>(
        initialValue: _selectValues[field.name],
        isExpanded: true,
        decoration: InputDecoration(labelText: field.label),
        items: [
          const DropdownMenuItem(value: null, child: Text('انتخاب نشده')),
          for (final option in field.options)
            DropdownMenuItem(value: option, child: Text(option)),
        ],
        validator: (value) {
          if (field.required && (value == null || value.trim().isEmpty)) {
            return 'این فیلد لازم است';
          }
          return null;
        },
        onChanged: (value) {
          setState(() {
            _selectValues[field.name] = value;
          });
        },
      );
    }

    if (field.type == FieldType.checkbox) {
      return CheckboxListTile(
        value: _checkboxValues[field.name] ?? false,
        onChanged: (value) {
          setState(() {
            _checkboxValues[field.name] = value ?? false;
          });
        },
        title: Text(field.label),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
      );
    }

    final isNumber = field.type == FieldType.number;
    final isMultiline = field.type == FieldType.multiline;
    final isDateLike =
        field.type == FieldType.date || field.type == FieldType.month;
    final isDate = field.type == FieldType.date;
    final isMonth = field.type == FieldType.month;
    return TextFormField(
      controller: _textControllers[field.name],
      readOnly: isDateLike,
      onTap: isDateLike ? () => _pickDateLikeField(field) : null,
      minLines: isMultiline ? 3 : 1,
      maxLines: isMultiline ? 6 : 1,
      textDirection: isNumber || isDateLike
          ? TextDirection.ltr
          : TextDirection.rtl,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true)
          : isMultiline
          ? TextInputType.multiline
          : TextInputType.text,
      inputFormatters: isNumber
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩.,٫٬\s-]'))]
          : null,
      decoration: InputDecoration(
        labelText: field.label,
        helperText: isDate
            ? 'انتخاب تاریخ'
            : isMonth
            ? 'انتخاب ماه'
            : null,
        suffixIcon: isDateLike
            ? IconButton(
                tooltip: isDate ? 'انتخاب تاریخ' : 'انتخاب ماه',
                onPressed: () => _pickDateLikeField(field),
                icon: Icon(
                  isDate ? Icons.event_outlined : Icons.calendar_month_outlined,
                ),
              )
            : null,
      ),
      validator: (value) {
        if (field.required && (value == null || value.trim().isEmpty)) {
          return 'این فیلد لازم است';
        }
        return null;
      },
    );
  }

  Future<void> _pickDateLikeField(FieldConfig field) async {
    final controller = _textControllers[field.name];
    if (controller == null) {
      return;
    }

    final picker = field.type == FieldType.month
        ? showPlannerMonthPicker(context, initialValue: controller.text)
        : showPlannerDatePicker(context, initialValue: controller.text);
    final picked = await picker;
    if (!mounted) {
      return;
    }
    if (picked != null) {
      setState(() {
        controller.text = picked;
      });
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final values = <String, Object?>{};
    for (final field in widget.config.fields) {
      if (field.type == FieldType.checkbox) {
        values[field.name] = _checkboxValues[field.name] ?? false;
      } else if (field.type == FieldType.select) {
        values[field.name] = _selectValues[field.name];
      } else {
        values[field.name] = _textControllers[field.name]?.text;
      }
    }
    widget.onSave(values);
    Navigator.pop(context, true);
  }
}

class DailyScheduleSection extends StatefulWidget {
  const DailyScheduleSection({
    super.key,
    required this.db,
    required this.dayId,
  });

  final PlannerDatabase db;
  final int dayId;

  @override
  State<DailyScheduleSection> createState() => _DailyScheduleSectionState();
}

class _DailyScheduleSectionState extends State<DailyScheduleSection> {
  final _controllers = <int, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'برنامه ساعتی روز',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (var hour = 5; hour <= 24; hour += 1) ...[
            Row(
              children: [
                SizedBox(
                  width: 42,
                  child: Text(
                    hour.toString(),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _controllers[hour],
                    decoration: InputDecoration(labelText: 'برنامه ساعت $hour'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('ذخیره برنامه روز'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xff0f7f76),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _load() {
    for (final row in widget.db.getDailySchedule(widget.dayId)) {
      final hour = row['hour'] as int;
      _controllers[hour] = TextEditingController(
        text: (row['plan'] ?? '').toString(),
      );
    }
  }

  void _save() {
    widget.db.saveDailySchedule(widget.dayId, {
      for (var hour = 5; hour <= 24; hour += 1)
        hour: _controllers[hour]?.text ?? '',
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('برنامه روز ذخیره شد')));
  }
}

class DailyHabitsSection extends StatefulWidget {
  const DailyHabitsSection({super.key, required this.db, required this.dayId});

  final PlannerDatabase db;
  final int dayId;

  @override
  State<DailyHabitsSection> createState() => _DailyHabitsSectionState();
}

class _DailyHabitsSectionState extends State<DailyHabitsSection> {
  @override
  Widget build(BuildContext context) {
    final checks = widget.db.getDailyHabitChecks(widget.dayId);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'عادت های امروز',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final check in checks)
            CheckboxListTile(
              value: check.done,
              title: Text(check.habit.title),
              subtitle: check.habit.topic.isEmpty
                  ? null
                  : Text(check.habit.topic),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (value) {
                widget.db.setDailyHabit(
                  widget.dayId,
                  check.habit.id,
                  value ?? false,
                );
                setState(() {});
              },
            ),
        ],
      ),
    );
  }
}

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key, required this.db});

  final PlannerDatabase db;

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  late String _monthKey;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _monthKey = todayMonthKey();
    _controller = TextEditingController(text: _monthKey);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grid = widget.db.getHabitMonthGrid(_monthKey);
    return PlannerScaffold(
      db: widget.db,
      title: 'Habit tracker',
      subtitle: 'عادت ها را مدیریت کنید و برای هر روز ماه علامت بزنید.',
      children: [
        PeriodCard(
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  readOnly: true,
                  onTap: _pickMonth,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: 'ماه',
                    suffixIcon: IconButton(
                      tooltip: 'انتخاب ماه',
                      onPressed: _pickMonth,
                      icon: const Icon(Icons.calendar_month_outlined),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'ماه جاری',
                onPressed: () => _applyMonth(todayMonthKey()),
                icon: const Icon(Icons.today_outlined),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'عادت ها',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'افزودن عادت',
                    onPressed: () => _showHabitForm(),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final habit in widget.db.getHabits()) ...[
                Card(
                  child: ListTile(
                    title: Text(habit.title),
                    subtitle: habit.topic.isEmpty ? null : Text(habit.topic),
                    leading: const Icon(Icons.done_all_outlined),
                    trailing: Wrap(
                      children: [
                        IconButton(
                          tooltip: 'ویرایش',
                          onPressed: () => _showHabitForm(habit: habit),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          onPressed: () => _deleteHabit(habit.id),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'پیگیری ماهانه',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowHeight: 42,
                  dataRowMinHeight: 44,
                  dataRowMaxHeight: 54,
                  columns: [
                    const DataColumn(label: Text('عادت')),
                    for (final day in grid.days)
                      DataColumn(
                        label: Text(
                          day.substring(8),
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                  ],
                  rows: [
                    for (final habit in grid.habits)
                      DataRow(
                        cells: [
                          DataCell(
                            SizedBox(width: 120, child: Text(habit.title)),
                          ),
                          for (final day in grid.days)
                            DataCell(
                              IconButton(
                                tooltip: day,
                                icon: Icon(
                                  habit.checks[day] == true
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: habit.checks[day] == true
                                      ? const Color(0xff0f7f76)
                                      : const Color(0xff93a09a),
                                ),
                                onPressed: () {
                                  final dayRow = widget.db.ensureDay(day);
                                  widget.db.setDailyHabit(
                                    dayRow['id'] as int,
                                    habit.id,
                                    !(habit.checks[day] ?? false),
                                  );
                                  setState(() {});
                                },
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _applyMonth(String value) {
    setState(() {
      _monthKey = value.trim().isEmpty ? todayMonthKey() : value.trim();
      _controller.text = _monthKey;
    });
  }

  Future<void> _pickMonth() async {
    final picked = await showPlannerMonthPicker(
      context,
      initialValue: _monthKey,
    );
    if (picked != null) {
      _applyMonth(picked);
    }
  }

  Future<void> _showHabitForm({Habit? habit}) async {
    final titleController = TextEditingController(text: habit?.title ?? '');
    final topicController = TextEditingController(text: habit?.topic ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(habit == null ? 'افزودن عادت' : 'ویرایش عادت'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'عادت'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: topicController,
                decoration: const InputDecoration(labelText: 'موضوع'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('ذخیره'),
            ),
          ],
        );
      },
    );
    if (saved == true) {
      if (habit == null) {
        widget.db.addHabit(titleController.text, topicController.text);
      } else {
        widget.db.updateHabit(
          habit.id,
          titleController.text,
          topicController.text,
        );
      }
      if (mounted) {
        setState(() {});
      }
    }
    titleController.dispose();
    topicController.dispose();
  }

  Future<void> _deleteHabit(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('حذف عادت؟'),
          content: const Text('همه علامت های این عادت هم حذف می شوند.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      widget.db.deleteHabit(id);
      if (mounted) {
        setState(() {});
      }
    }
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(padding: padding, child: child),
    );
  }
}

class PeriodCard extends StatelessWidget {
  const PeriodCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SectionCard(child: child);
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xfffbfcfa),
        border: Border.all(color: const Color(0xffe1e7e2)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text('موردی ثبت نشده است.'),
    );
  }
}

Future<String?> showPlannerDatePicker(
  BuildContext context, {
  required String initialValue,
}) async {
  final picked = await showDatePicker(
    context: context,
    locale: const Locale('fa', 'IR'),
    initialDate: _dateFromKey(initialValue) ?? DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
    initialEntryMode: DatePickerEntryMode.calendarOnly,
    builder: (context, child) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      );
    },
  );

  return picked == null ? null : dateKey(picked);
}

Future<String?> showPlannerMonthPicker(
  BuildContext context, {
  required String initialValue,
}) {
  final initial = _monthFromKey(initialValue);
  var selectedYear = initial.$1;
  var selectedMonth = initial.$2;

  return showDialog<String>(
    context: context,
    builder: (context) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('انتخاب ماه'),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: 'سال قبل',
                          onPressed: () {
                            setDialogState(() {
                              selectedYear -= 1;
                            });
                          },
                          icon: const Icon(Icons.chevron_right),
                        ),
                        SizedBox(
                          width: 96,
                          child: Center(
                            child: Text(
                              selectedYear.toString(),
                              textDirection: TextDirection.ltr,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'سال بعد',
                          onPressed: () {
                            setDialogState(() {
                              selectedYear += 1;
                            });
                          },
                          icon: const Icon(Icons.chevron_left),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 3,
                      childAspectRatio: 2.6,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      children: [
                        for (var month = 1; month <= 12; month += 1)
                          ChoiceChip(
                            label: Text(
                              month.toString().padLeft(2, '0'),
                              textDirection: TextDirection.ltr,
                            ),
                            selected: selectedMonth == month,
                            onSelected: (_) {
                              setDialogState(() {
                                selectedMonth = month;
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  onPressed: () {
                    final year = selectedYear.toString().padLeft(4, '0');
                    final month = selectedMonth.toString().padLeft(2, '0');
                    Navigator.pop(context, '$year-$month');
                  },
                  child: const Text('انتخاب'),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

DateTime? _dateFromKey(String value) {
  if (value.trim().isEmpty) {
    return null;
  }
  return DateTime.tryParse('${value.trim()}T12:00:00');
}

(int, int) _monthFromKey(String value) {
  final now = DateTime.now();
  final parts = value.split('-').map(int.tryParse).toList();
  final year = parts.isNotEmpty && parts[0] != null ? parts[0]! : now.year;
  final month = parts.length > 1 && parts[1] != null ? parts[1]! : now.month;
  return (year.clamp(2000, 2100), month.clamp(1, 12));
}

IconData _sectionIcon(String slug) {
  return switch (slug) {
    'income' => Icons.account_balance_wallet_outlined,
    'shopping' => Icons.shopping_bag_outlined,
    'debts' => Icons.account_balance_outlined,
    'goals' => Icons.track_changes_outlined,
    'media' => Icons.video_library_outlined,
    'library' => Icons.menu_book_outlined,
    'student' => Icons.school_outlined,
    'work' => Icons.work_outline,
    'habits' => Icons.done_all_outlined,
    _ => Icons.folder_outlined,
  };
}

String _displayValue(FieldConfig field, Object? value) {
  if (field.type == FieldType.checkbox) {
    return value == true || value == 1 ? 'بله' : 'خیر';
  }
  return value?.toString() ?? '';
}
