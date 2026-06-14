import { DailyHabits } from "@/components/DailyHabits";
import { DailySchedule } from "@/components/DailySchedule";
import { DaySelector } from "@/components/PeriodSelectors";
import { TableSection } from "@/components/TableSection";
import {
  ensureDay,
  getDailyHabitChecks,
  getDailySchedule,
  selectRows,
} from "@/lib/db";
import { currentDateKey, formatPersianDate, getParam } from "@/lib/date";
import { tableConfigs } from "@/lib/planner-schema";

type SearchParams = Promise<Record<string, string | string[] | undefined>>;

export default async function DayPage({ searchParams }: { searchParams?: SearchParams }) {
  const query = (await searchParams) ?? {};
  const dateKey = getParam(query.date, currentDateKey());
  const day = ensureDay(dateKey);
  const dayId = Number(day.id);
  const currentPath = `/day?date=${dateKey}`;
  const sections = [
    tableConfigs.dailyTopTasks,
    tableConfigs.dailyShoppingList,
    tableConfigs.dailyPurchases,
    tableConfigs.dailyIncome,
    tableConfigs.dailyDebts,
    tableConfigs.dailyStudyTasks,
    tableConfigs.dailyWorkTasks,
  ];

  return (
    <div className="page">
      <header className="page-header">
        <div>
          <p className="eyebrow">بخش روزانه</p>
          <h1>{formatPersianDate(dateKey)}</h1>
        </div>
        <DaySelector dateKey={dateKey} />
      </header>

      <div className="stack">
        <DailySchedule dayId={dayId} rows={getDailySchedule(dayId)} currentPath={currentPath} />
        <DailyHabits dayId={dayId} habits={getDailyHabitChecks(dayId)} currentPath={currentPath} />
        {sections.map((config) => (
          <TableSection
            config={config}
            rows={selectRows(config, { day_id: dayId })}
            context={{ day_id: dayId }}
            currentPath={currentPath}
            key={config.key}
          />
        ))}
      </div>
    </div>
  );
}
