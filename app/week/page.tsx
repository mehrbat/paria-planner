import { WeekSelector } from "@/components/PeriodSelectors";
import { TableSection } from "@/components/TableSection";
import { ensureWeek, selectRows } from "@/lib/db";
import { clampWeek, currentMonthKey, formatPersianMonth, getParam } from "@/lib/date";
import { tableConfigs } from "@/lib/planner-schema";

type SearchParams = Promise<Record<string, string | string[] | undefined>>;

export default async function WeekPage({ searchParams }: { searchParams?: SearchParams }) {
  const query = (await searchParams) ?? {};
  const monthKey = getParam(query.month, currentMonthKey());
  const weekNumber = clampWeek(query.week);
  const week = ensureWeek(monthKey, weekNumber);
  const weekId = Number(week.id);
  const currentPath = `/week?month=${monthKey}&week=${weekNumber}`;
  const sections = [tableConfigs.weeklyShopping, tableConfigs.weeklyDebts, tableConfigs.weeklyPriorities];

  return (
    <div className="page">
      <header className="page-header">
        <div>
          <p className="eyebrow">بخش هفتگی</p>
          <h1>
            هفته {weekNumber}، {formatPersianMonth(monthKey)}
          </h1>
        </div>
        <WeekSelector monthKey={monthKey} weekNumber={weekNumber} />
      </header>

      <div className="stack">
        {sections.map((config) => (
          <TableSection
            config={config}
            rows={selectRows(config, { week_id: weekId })}
            context={{ week_id: weekId }}
            currentPath={currentPath}
            key={config.key}
          />
        ))}
      </div>
    </div>
  );
}
