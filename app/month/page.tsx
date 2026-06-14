import { MonthSelector } from "@/components/PeriodSelectors";
import { TableSection } from "@/components/TableSection";
import { ensureMonth, selectRows } from "@/lib/db";
import { currentMonthKey, formatPersianMonth, getParam } from "@/lib/date";
import { tableConfigs } from "@/lib/planner-schema";

type SearchParams = Promise<Record<string, string | string[] | undefined>>;

export default async function MonthPage({ searchParams }: { searchParams?: SearchParams }) {
  const query = (await searchParams) ?? {};
  const monthKey = getParam(query.month, currentMonthKey());
  const month = ensureMonth(monthKey);
  const monthId = Number(month.id);
  const currentPath = `/month?month=${monthKey}`;
  const sections = [
    tableConfigs.monthlyTasks,
    tableConfigs.monthlyGoals,
    tableConfigs.monthlyShopping,
    tableConfigs.monthlyDebts,
  ];

  return (
    <div className="page">
      <header className="page-header">
        <div>
          <p className="eyebrow">قسمت ماهانه</p>
          <h1>{formatPersianMonth(monthKey)}</h1>
        </div>
        <MonthSelector monthKey={monthKey} />
      </header>

      <div className="stack">
        {sections.map((config) => (
          <TableSection
            config={config}
            rows={selectRows(config, { month_id: monthId })}
            context={{ month_id: monthId }}
            currentPath={currentPath}
            key={config.key}
          />
        ))}
      </div>
    </div>
  );
}
