import { notFound } from "next/navigation";
import { HabitTracker } from "@/components/HabitTracker";
import { MonthSelector } from "@/components/PeriodSelectors";
import { TableSection } from "@/components/TableSection";
import { getHabitMonthGrid, selectRows } from "@/lib/db";
import { currentMonthKey, formatPersianMonth, getParam } from "@/lib/date";
import { collectionSections, getCollection, getTableConfig } from "@/lib/planner-schema";

type PageProps = {
  params: Promise<{ slug: string }>;
  searchParams?: Promise<Record<string, string | string[] | undefined>>;
};

export function generateStaticParams() {
  return collectionSections.map((section) => ({ slug: section.slug }));
}

export default async function CollectionPage({ params, searchParams }: PageProps) {
  const { slug } = await params;
  const query = (await searchParams) ?? {};
  const section = getCollection(slug);
  if (!section) {
    notFound();
  }

  if (section.slug === "habits") {
    const monthKey = getParam(query.month, currentMonthKey());
    const currentPath = `/collections/habits?month=${monthKey}`;
    return (
      <div className="page">
        <header className="page-header">
          <div>
            <p className="eyebrow">{section.title}</p>
            <h1>{formatPersianMonth(monthKey)}</h1>
          </div>
          <MonthSelector monthKey={monthKey} />
        </header>
        <HabitTracker grid={getHabitMonthGrid(monthKey)} currentPath={currentPath} />
      </div>
    );
  }

  const currentPath = `/collections/${section.slug}`;
  return (
    <div className="page">
      <header className="page-header">
        <div>
          <p className="eyebrow">بخش های تکمیلی</p>
          <h1>{section.title}</h1>
        </div>
      </header>

      <div className="stack">
        {section.tableKeys.map((tableKey) => {
          const config = getTableConfig(tableKey);
          return <TableSection config={config} rows={selectRows(config)} currentPath={currentPath} key={config.key} />;
        })}
      </div>
    </div>
  );
}
